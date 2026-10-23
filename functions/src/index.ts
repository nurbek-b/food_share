import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { onDocumentCreated, onDocumentUpdated } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

import {
  AUTO_COMPLETE_HOURS,
  BATCH_PRIVATE,
  BATCH_PRIVATE_PICKUP_DOC,
  BUYER_GO_MINUTES,
  COLLECTIONS,
  OrderStatus,
  SELLER_EXTENSION_MINUTES,
  SELLER_RESPONSE_MINUTES,
} from "./constants";

admin.initializeApp();
const db = admin.firestore();
const { FieldValue, Timestamp } = admin.firestore;

/**
 * Order lifecycle (see docs/ORDER_LIFECYCLE.md):
 *
 *   pending --accept--> accepted --"Иду"--> onTheWay --received--> completed
 *      |                   |                    |
 *      |--decline--> declined                   |--no-show--> noShow
 *      |--10 min timeout--> expired             |--2 h after pickup end--> completed
 *      |--buyer cancel--> cancelled             |--buyer cancel--> cancelled
 *                          |--15 min timeout--> expired
 *
 * The functions below are the ONLY writers of orders and of the stock fields
 * on a batch (remainingQuantity / reservedQuantity / soldQuantity); the
 * Firestore rules forbid clients from touching either. Every mutation runs
 * in a transaction so racing buyers can never oversell.
 */

type Tx = admin.firestore.Transaction;
type DocRef = admin.firestore.DocumentReference;

const nowPlusMinutes = (min: number) => Timestamp.fromMillis(Date.now() + min * 60_000);

function requireAuth(auth: { uid: string } | undefined): string {
  if (!auth) throw new HttpsError("unauthenticated", "Sign in required.");
  return auth.uid;
}

function requireString(value: unknown, name: string): string {
  if (typeof value !== "string" || value.length === 0) {
    throw new HttpsError("invalid-argument", `${name} is required.`);
  }
  return value;
}

/** Returns held stock to the sellable pool. */
function releaseStock(tx: Tx, batchRef: DocRef, quantity: number) {
  tx.update(batchRef, {
    remainingQuantity: FieldValue.increment(quantity),
    reservedQuantity: FieldValue.increment(-quantity),
  });
}

/** In-app notification record (a push trigger can be attached later). */
function notify(tx: Tx, userId: string, type: string, orderId: string, extra: Record<string, unknown> = {}) {
  tx.set(db.collection(COLLECTIONS.notifications).doc(), {
    userId,
    type,
    orderId,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
    ...extra,
  });
}

/** Great-circle distance in km. */
function distanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) ** 2 + Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return 6371 * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

interface CreateOrderRequest {
  batchId: string;
  quantity: number;
  /** Selected add-ons by name; prices are always taken from the batch. */
  addons?: { name: string; count: number }[];
  fulfillment?: "pickup" | "delivery";
  delivery?: { lat: number; lng: number; text: string };
}

/** Buyer asks to buy [quantity] portions. Stock is held immediately. */
export const createOrder = onCall<CreateOrderRequest>(async (request) => {
  const buyerId = requireAuth(request.auth);
  const batchId = requireString(request.data.batchId, "batchId");
  const quantity = request.data.quantity;
  if (!Number.isInteger(quantity) || quantity < 1) {
    throw new HttpsError("invalid-argument", "quantity must be a whole number >= 1.");
  }

  const batchRef = db.collection(COLLECTIONS.batches).doc(batchId);
  const buyerRef = db.collection(COLLECTIONS.users).doc(buyerId);
  const orderRef = db.collection(COLLECTIONS.orders).doc();

  await db.runTransaction(async (tx) => {
    const [batchSnap, buyerSnap] = await Promise.all([tx.get(batchRef), tx.get(buyerRef)]);
    if (!batchSnap.exists) throw new HttpsError("not-found", "Batch not found.");
    const batch = batchSnap.data()!;
    const blockSnap = await tx.get(
      db.collection(COLLECTIONS.users).doc(batch.sellerId).collection("blocks").doc(buyerId),
    );
    if (blockSnap.exists) {
      throw new HttpsError("permission-denied", "The seller is not accepting orders from you.");
    }
    if (batch.sellerId === buyerId) {
      throw new HttpsError("failed-precondition", "You cannot order your own dish.");
    }
    if (batch.status === "soldOut" || batch.status === "paused") {
      throw new HttpsError("failed-precondition", "Orders are closed for this batch.");
    }
    if ((batch.remainingQuantity ?? 0) < quantity) {
      throw new HttpsError("failed-precondition", "Not enough stock remaining.");
    }

    // ---- add-ons: priced from the batch document, never from the client.
    const batchAddons = (Array.isArray(batch.addons) ? batch.addons : []) as { name: string; price: number }[];
    const selections = Array.isArray(request.data.addons) ? request.data.addons : [];
    if (selections.length > 10) throw new HttpsError("invalid-argument", "Too many add-ons.");
    const orderAddons: { name: string; price: number; count: number }[] = [];
    let addonsTotal = 0;
    for (const sel of selections) {
      const count = sel?.count;
      if (!Number.isInteger(count) || count < 0 || count > 20) {
        throw new HttpsError("invalid-argument", "Invalid add-on count.");
      }
      if (count === 0) continue;
      const found = batchAddons.find((a) => a.name === sel.name);
      if (!found) throw new HttpsError("invalid-argument", "Unknown add-on.");
      orderAddons.push({ name: found.name, price: found.price, count });
      addonsTotal += found.price * count;
    }

    // ---- delivery: only if the seller offers it and the address is in range.
    const isDelivery = request.data.fulfillment === "delivery";
    let deliveryAddress: string | null = null;
    let deliveryLat: number | null = null;
    let deliveryLng: number | null = null;
    let deliveryDistance: number | null = null;
    let deliveryFee = 0;
    if (isDelivery) {
      const radius = Number(batch.deliveryRadiusKm);
      if (batch.deliveryAvailable !== true || !(radius > 0)) {
        throw new HttpsError("failed-precondition", "Delivery is not offered for this dish.");
      }
      const d = request.data.delivery;
      const text = typeof d?.text === "string" ? d.text.trim() : "";
      if (!text || text.length > 200 || typeof d?.lat !== "number" || typeof d?.lng !== "number") {
        throw new HttpsError("invalid-argument", "A valid delivery address is required.");
      }
      const km = distanceKm(Number(batch.latitude), Number(batch.longitude), d.lat, d.lng);
      if (!(km <= radius)) {
        throw new HttpsError("failed-precondition", "The address is outside the delivery radius.");
      }
      deliveryAddress = text;
      deliveryLat = d.lat;
      deliveryLng = d.lng;
      deliveryDistance = Math.round(km * 10) / 10;
      deliveryFee = Math.max(0, Math.round(Number(batch.deliveryFee) || 0));
    }

    const pickupEnd = (batch.pickupEnd ?? batch.availabilityTime) as admin.firestore.Timestamp | undefined;
    const autoCompleteAt = pickupEnd
      ? Timestamp.fromMillis(pickupEnd.toMillis() + AUTO_COMPLETE_HOURS * 3_600_000)
      : nowPlusMinutes(AUTO_COMPLETE_HOURS * 60 + 24 * 60);

    releaseStockInverse(tx, batchRef, quantity);

    tx.set(orderRef, {
      batchId,
      batchTitle: batch.title ?? "",
      batchImageUrl: (batch.imageUrls && batch.imageUrls[0]) ?? "",
      buyerId,
      buyerName: buyerSnap.data()?.name ?? "",
      sellerId: batch.sellerId,
      sellerName: batch.sellerName ?? "",
      quantity,
      unitPrice: batch.price ?? 0,
      totalPrice: (batch.price ?? 0) * quantity + addonsTotal + deliveryFee,
      deliveryFee,
      addons: orderAddons,
      addonsTotal,
      fulfillment: isDelivery ? "delivery" : "pickup",
      deliveryAddress,
      deliveryLat,
      deliveryLng,
      deliveryDistanceKm: deliveryDistance,
      status: OrderStatus.pending,
      sellerResponseDeadline: nowPlusMinutes(SELLER_RESPONSE_MINUTES),
      responseExtended: false,
      goDeadline: null,
      pickupStart: batch.pickupStart ?? batch.availabilityTime ?? null,
      pickupEnd: pickupEnd ?? null,
      autoCompleteAt,
      pickupPlace: null, // revealed to the buyer only after "Иду"
      paymentMethod: "cash_on_pickup",
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });
    notify(tx, batch.sellerId, "order_new", orderRef.id, { batchTitle: batch.title ?? "" });
  });

  logger.info("createOrder ok", { orderId: orderRef.id, batchId, buyerId, quantity });
  return { orderId: orderRef.id };
});

/**
 * Seller changes how many portions a dish has in total. Already reserved or
 * sold portions are kept; the free stock is recomputed in one transaction.
 */
export const updateBatchQuantity = onCall<{ batchId: string; totalQuantity: number }>(async (request) => {
  const uid = requireAuth(request.auth);
  const batchId = requireString(request.data.batchId, "batchId");
  const total = request.data.totalQuantity;
  if (!Number.isInteger(total) || total < 1 || total > 500) {
    throw new HttpsError("invalid-argument", "totalQuantity must be a whole number from 1 to 500.");
  }
  const batchRef = db.collection(COLLECTIONS.batches).doc(batchId);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(batchRef);
    if (!snap.exists) throw new HttpsError("not-found", "Batch not found.");
    const batch = snap.data()!;
    if (batch.sellerId !== uid) throw new HttpsError("permission-denied", "Not your dish.");
    const taken = (batch.reservedQuantity ?? 0) + (batch.soldQuantity ?? 0);
    if (total < taken) {
      throw new HttpsError("failed-precondition", `Already ordered or sold: ${taken}.`);
    }
    const remaining = total - taken;
    const update: Record<string, unknown> = { totalQuantity: total, remainingQuantity: remaining };
    if (remaining > 0 && batch.status === "soldOut") update.status = "available";
    tx.update(batchRef, update);
  });
  return { ok: true };
});

/** Holds stock: remaining -> reserved. */
function releaseStockInverse(tx: Tx, batchRef: DocRef, quantity: number) {
  tx.update(batchRef, {
    remainingQuantity: FieldValue.increment(-quantity),
    reservedQuantity: FieldValue.increment(quantity),
  });
}

interface RespondRequest {
  orderId: string;
  action: "accept" | "decline";
  reason?: string;
}

/** Seller accepts or declines a pending order (decline reason is optional). */
export const respondToOrder = onCall<RespondRequest>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const { action } = request.data;
  if (action !== "accept" && action !== "decline") {
    throw new HttpsError("invalid-argument", "action must be accept or decline.");
  }
  const reason = typeof request.data.reason === "string" ? request.data.reason.trim().slice(0, 200) : "";

  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.sellerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    if (order.status !== OrderStatus.pending) {
      throw new HttpsError("failed-precondition", "Order is no longer pending.");
    }
    if ((order.sellerResponseDeadline as admin.firestore.Timestamp).toMillis() < Date.now()) {
      throw new HttpsError("deadline-exceeded", "The response time has passed.");
    }

    if (action === "accept") {
      tx.update(orderRef, {
        status: OrderStatus.accepted,
        goDeadline: nowPlusMinutes(BUYER_GO_MINUTES),
        updatedAt: FieldValue.serverTimestamp(),
      });
      notify(tx, order.buyerId, "order_accepted", orderId, { batchTitle: order.batchTitle });
    } else {
      releaseStock(tx, db.collection(COLLECTIONS.batches).doc(order.batchId), order.quantity);
      tx.update(orderRef, {
        status: OrderStatus.declined,
        declineReason: reason,
        updatedAt: FieldValue.serverTimestamp(),
      });
      notify(tx, order.buyerId, "order_declined", orderId, { batchTitle: order.batchTitle });
    }
  });
  return { ok: true };
});

/** Seller asks for one extra 10 minutes to answer. Allowed once. */
export const extendOrderResponse = onCall<{ orderId: string }>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.sellerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    if (order.status !== OrderStatus.pending) {
      throw new HttpsError("failed-precondition", "Order is no longer pending.");
    }
    if (order.responseExtended === true) {
      throw new HttpsError("failed-precondition", "The response time was already extended.");
    }
    const current = (order.sellerResponseDeadline as admin.firestore.Timestamp).toMillis();
    if (current < Date.now()) throw new HttpsError("deadline-exceeded", "The response time has passed.");
    tx.update(orderRef, {
      sellerResponseDeadline: Timestamp.fromMillis(current + SELLER_EXTENSION_MINUTES * 60_000),
      responseExtended: true,
      updatedAt: FieldValue.serverTimestamp(),
    });
    notify(tx, order.buyerId, "order_extended", orderId, { batchTitle: order.batchTitle });
  });
  return { ok: true };
});

/**
 * Buyer presses "Иду" within 15 minutes of acceptance. Only now is the exact
 * pickup place copied onto the order, so it is never visible earlier.
 */
export const markOnTheWay = onCall<{ orderId: string }>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.buyerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    if (order.status !== OrderStatus.accepted) {
      throw new HttpsError("failed-precondition", "Order is not waiting for you.");
    }
    if ((order.goDeadline as admin.firestore.Timestamp).toMillis() < Date.now()) {
      throw new HttpsError("deadline-exceeded", "The time to confirm has passed.");
    }
    const pickupRef = db
      .collection(COLLECTIONS.batches)
      .doc(order.batchId)
      .collection(BATCH_PRIVATE)
      .doc(BATCH_PRIVATE_PICKUP_DOC);
    const sellerRef = db.collection(COLLECTIONS.users).doc(order.sellerId);
    const [pickupSnap, sellerSnap] = await Promise.all([tx.get(pickupRef), tx.get(sellerRef)]);
    const place = (pickupSnap.data()?.place ?? sellerSnap.data()?.address ?? "") as string;

    tx.update(orderRef, {
      status: OrderStatus.onTheWay,
      pickupPlace: order.fulfillment === "delivery" ? null : place,
      updatedAt: FieldValue.serverTimestamp(),
    });
    notify(tx, order.sellerId, "order_on_the_way", orderId, { batchTitle: order.batchTitle });
  });
  return { ok: true };
});

/** Buyer cancels before pickup. Stock goes back; after cooking this is only a warning in the UI. */
export const cancelOrder = onCall<{ orderId: string }>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.buyerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    const cancellable: string[] = [OrderStatus.pending, OrderStatus.accepted, OrderStatus.onTheWay];
    if (!cancellable.includes(order.status)) {
      throw new HttpsError("failed-precondition", "This order can no longer be cancelled.");
    }
    releaseStock(tx, db.collection(COLLECTIONS.batches).doc(order.batchId), order.quantity);
    tx.update(orderRef, { status: OrderStatus.cancelled, updatedAt: FieldValue.serverTimestamp() });
    notify(tx, order.sellerId, "order_cancelled", orderId, { batchTitle: order.batchTitle });
  });
  return { ok: true };
});

/** Buyer taps "Я получил заказ": the portions move from reserved to sold. */
export const confirmReceived = onCall<{ orderId: string }>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.buyerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    if (order.status !== OrderStatus.onTheWay) {
      throw new HttpsError("failed-precondition", "Order is not on the way.");
    }
    completeInTx(tx, orderRef, order, "buyerConfirmed");
    notify(tx, order.sellerId, "order_completed", orderId, { batchTitle: order.batchTitle });
  });
  return { ok: true };
});

/** Seller decides that the buyer never came. Stock returns to the pool. */
export const reportNoShow = onCall<{ orderId: string }>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(orderRef);
    if (!snap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = snap.data()!;
    if (order.sellerId !== uid) throw new HttpsError("permission-denied", "Not your order.");
    if (order.status !== OrderStatus.onTheWay && order.status !== OrderStatus.accepted) {
      throw new HttpsError("failed-precondition", "No-show can only be marked for an open pickup.");
    }
    releaseStock(tx, db.collection(COLLECTIONS.batches).doc(order.batchId), order.quantity);
    tx.update(orderRef, { status: OrderStatus.noShow, updatedAt: FieldValue.serverTimestamp() });
    notify(tx, order.buyerId, "order_no_show", orderId, { batchTitle: order.batchTitle });
  });
  return { ok: true };
});

function completeInTx(tx: Tx, orderRef: DocRef, order: admin.firestore.DocumentData, endReason: string) {
  tx.update(db.collection(COLLECTIONS.batches).doc(order.batchId), {
    reservedQuantity: FieldValue.increment(-order.quantity),
    soldQuantity: FieldValue.increment(order.quantity),
  });
  tx.update(orderRef, {
    status: OrderStatus.completed,
    endReason,
    completedAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
}

/**
 * Every minute: moves orders whose timer ran out.
 *  - pending past sellerResponseDeadline  -> expired (seller did not answer)
 *  - accepted past goDeadline             -> expired (buyer did not press "Иду")
 *  - onTheWay past autoCompleteAt         -> completed automatically
 */
export const processOrderTimers = onSchedule("every 1 minutes", async () => {
  const now = Timestamp.now();
  const orders = db.collection(COLLECTIONS.orders);

  const [pending, accepted, onTheWay] = await Promise.all([
    orders.where("status", "==", OrderStatus.pending).where("sellerResponseDeadline", "<", now).limit(200).get(),
    orders.where("status", "==", OrderStatus.accepted).where("goDeadline", "<", now).limit(200).get(),
    orders.where("status", "==", OrderStatus.onTheWay).where("autoCompleteAt", "<", now).limit(200).get(),
  ]);

  const handle = async (
    doc: admin.firestore.QueryDocumentSnapshot,
    expected: string,
    apply: (tx: Tx, order: admin.firestore.DocumentData) => void,
  ) => {
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(doc.ref);
      const order = snap.data();
      if (!order || order.status !== expected) return; // someone acted in the meantime
      apply(tx, order);
    });
  };

  await Promise.all([
    ...pending.docs.map((d) =>
      handle(d, OrderStatus.pending, (tx, order) => {
        releaseStock(tx, db.collection(COLLECTIONS.batches).doc(order.batchId), order.quantity);
        tx.update(d.ref, { status: OrderStatus.expired, endReason: "sellerNoResponse", updatedAt: FieldValue.serverTimestamp() });
        notify(tx, order.buyerId, "order_expired", d.id, { batchTitle: order.batchTitle });
      }),
    ),
    ...accepted.docs.map((d) =>
      handle(d, OrderStatus.accepted, (tx, order) => {
        releaseStock(tx, db.collection(COLLECTIONS.batches).doc(order.batchId), order.quantity);
        tx.update(d.ref, { status: OrderStatus.expired, endReason: "buyerNoGo", updatedAt: FieldValue.serverTimestamp() });
        notify(tx, order.buyerId, "order_expired", d.id, { batchTitle: order.batchTitle });
        notify(tx, order.sellerId, "order_expired", d.id, { batchTitle: order.batchTitle });
      }),
    ),
    ...onTheWay.docs.map((d) =>
      handle(d, OrderStatus.onTheWay, (tx, order) => completeInTx(tx, d.ref, order, "autoCompleted")),
    ),
  ]);

  logger.info("processOrderTimers", {
    expiredPending: pending.size,
    expiredAccepted: accepted.size,
    autoCompleted: onTheWay.size,
  });
});

const PUSH_TEXT: Record<string, string> = {
  order_new: "Новая заявка",
  order_accepted: "Продавец принял заявку — нажмите «Иду»",
  order_declined: "Продавец отклонил заявку",
  order_extended: "Продавец продлил ответ",
  order_on_the_way: "Покупатель идёт за заказом",
  order_cancelled: "Покупатель отменил заказ",
  order_completed: "Заказ выдан",
  order_no_show: "Продавец отметил, что вы не пришли",
  order_expired: "Время вышло, заказ закрыт",
  batch_cooking: "Продавец начал готовить ваш заказ",
  batch_ready: "Блюдо готово — можно забирать",
  batch_eta_due: "Блюдо уже должно быть готово — отметьте статус",
  batch_delayed: "Блюдо задерживается — продавец ещё готовит",
  new_follower: "У вас новый подписчик",
  followed_new_dish: "Новое блюдо от продавца, на которого вы подписаны",
};

/**
 * The seller moves a dish through planned -> cooking -> available (ready).
 * Everyone with a live order for it is told about the new stage.
 */
export const onBatchStatusChange = onDocumentUpdated("batches/{batchId}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;
  let type: string | null = null;
  let body: string | null = null;
  if (before.status !== after.status) {
    if (after.status === "cooking" && before.status === "planned") type = "batch_cooking";
    if (after.status === "available" && (before.status === "cooking" || before.status === "planned")) {
      type = "batch_ready";
    }
  } else if (
    (after.status === "planned" || after.status === "cooking") &&
    before.availabilityTime &&
    after.availabilityTime &&
    Math.abs(after.availabilityTime.toMillis() - before.availabilityTime.toMillis()) >= 5 * 60_000
  ) {
    // The seller moved the estimated ready time.
    type = "batch_eta";
    body = new Intl.DateTimeFormat("ru-RU", {
      hour: "2-digit",
      minute: "2-digit",
      timeZone: "Asia/Bishkek",
    }).format(after.availabilityTime.toDate());
  }
  if (!type) return;
  const orders = await db
    .collection(COLLECTIONS.orders)
    .where("batchId", "==", event.params.batchId)
    .where("status", "in", [OrderStatus.pending, OrderStatus.accepted, OrderStatus.onTheWay])
    .get();
  if (orders.empty) return;
  const wb = db.batch();
  for (const o of orders.docs) {
    wb.set(db.collection(COLLECTIONS.notifications).doc(), {
      userId: o.data().buyerId,
      type,
      orderId: o.id,
      batchTitle: after.title ?? "",
      ...(body ? { body } : {}),
      read: false,
      createdAt: FieldValue.serverTimestamp(),
    });
  }
  await wb.commit();
});

/**
 * Every 5 minutes: a dish that is still planned / cooking after its estimated
 * ready time gets one reminder to its seller ("mark the status"). A new
 * reminder is possible only after the seller moves the estimated time.
 */
const BUYER_DELAY_MS = 15 * 60_000;

export const remindOverdueDishes = onSchedule("every 5 minutes", async () => {
  const now = Timestamp.now();
  const dayAgo = Timestamp.fromMillis(now.toMillis() - 24 * 3_600_000);
  // Single-field range only (no composite index); status is filtered below.
  const snap = await db
    .collection(COLLECTIONS.batches)
    .where("availabilityTime", "<", now)
    .where("availabilityTime", ">", dayAgo)
    .limit(300)
    .get();
  const wb = db.batch();
  let count = 0;
  for (const doc of snap.docs) {
    const b = doc.data();
    if (b.status !== "planned" && b.status !== "cooking") continue;
    const etaMs = (b.availabilityTime as admin.firestore.Timestamp).toMillis();
    if (b.etaReminderFor === etaMs) continue;
    wb.set(db.collection(COLLECTIONS.notifications).doc(), {
      userId: b.sellerId,
      type: "batch_eta_due",
      orderId: "",
      batchId: doc.id,
      batchTitle: b.title ?? "",
      read: false,
      createdAt: FieldValue.serverTimestamp(),
    });
    wb.update(doc.ref, { etaReminderFor: etaMs });
    count++;
  }
  if (count > 0) await wb.commit();

  // Buyers: 15 minutes past the promised time and the dish is still not
  // ready -> one "it is delayed" note per order, again only after the seller
  // moves the estimated time.
  let delayed = 0;
  for (const doc of snap.docs) {
    const b = doc.data();
    if (b.status !== "planned" && b.status !== "cooking") continue;
    const etaMs = (b.availabilityTime as admin.firestore.Timestamp).toMillis();
    if (now.toMillis() - etaMs < BUYER_DELAY_MS || b.delayNotifiedFor === etaMs) continue;
    const orders = await db
      .collection(COLLECTIONS.orders)
      .where("batchId", "==", doc.id)
      .where("status", "in", [OrderStatus.pending, OrderStatus.accepted, OrderStatus.onTheWay])
      .get();
    const nb = db.batch();
    for (const o of orders.docs) {
      nb.set(db.collection(COLLECTIONS.notifications).doc(), {
        userId: o.data().buyerId,
        type: "batch_delayed",
        orderId: o.id,
        batchId: doc.id,
        batchTitle: b.title ?? "",
        read: false,
        createdAt: FieldValue.serverTimestamp(),
      });
    }
    nb.update(doc.ref, { delayNotifiedFor: etaMs });
    await nb.commit();
    delayed++;
  }
  logger.info("remindOverdueDishes", { reminded: count, delayed });
});

/** Someone followed a seller: tell the seller who. */
export const onNewFollower = onDocumentCreated("follows/{id}", async (event) => {
  const f = event.data?.data();
  if (!f || !f.sellerId || f.followerId === f.sellerId) return;
  const follower = await db.collection(COLLECTIONS.users).doc(f.followerId).get();
  await db.collection(COLLECTIONS.notifications).add({
    userId: f.sellerId,
    type: "new_follower",
    orderId: "",
    followerId: f.followerId,
    batchTitle: "",
    body: (follower.data()?.name as string | undefined) ?? "",
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });
});

const FOLLOWER_NOTIFY_COOLDOWN_MS = 60 * 60 * 1000;

/** A seller published a dish: tell everyone who follows them. */
export const onNewDishForFollowers = onDocumentCreated("batches/{batchId}", async (event) => {
  const b = event.data?.data();
  if (!b || !b.sellerId) return;
  // At most one announcement per seller per hour, so a seller adding several
  // dishes in a row does not spam their followers. The timestamp lives on the
  // seller's user doc; the transaction keeps parallel triggers from both passing.
  const sellerRef = db.collection(COLLECTIONS.users).doc(b.sellerId);
  const allowed = await db.runTransaction(async (tx) => {
    const last = (await tx.get(sellerRef)).data()?.lastFollowersNotifiedAt as admin.firestore.Timestamp | undefined;
    if (last && Date.now() - last.toMillis() < FOLLOWER_NOTIFY_COOLDOWN_MS) return false;
    tx.set(sellerRef, { lastFollowersNotifiedAt: FieldValue.serverTimestamp() }, { merge: true });
    return true;
  });
  if (!allowed) return;
  const followers = await db.collection("follows").where("sellerId", "==", b.sellerId).limit(2000).get();
  const docs = followers.docs.filter((d) => d.data().followerId !== b.sellerId);
  for (let i = 0; i < docs.length; i += 400) {
    const wb = db.batch();
    for (const d of docs.slice(i, i + 400)) {
      wb.set(db.collection(COLLECTIONS.notifications).doc(), {
        userId: d.data().followerId,
        type: "followed_new_dish",
        orderId: "",
        batchId: event.params.batchId,
        batchTitle: b.title ?? "",
        body: b.sellerName ?? "",
        read: false,
        createdAt: FieldValue.serverTimestamp(),
      });
    }
    await wb.commit();
  }
});

/** Sends an FCM push for every in-app notification record. */
export const pushNotification = onDocumentCreated("notifications/{id}", async (event) => {
  const n = event.data?.data();
  if (!n) return;
  const user = await db.collection(COLLECTIONS.users).doc(n.userId).get();
  const tokens = (user.data()?.fcmTokens ?? []) as string[];
  if (tokens.length === 0) return;
  const res = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: {
      title: n.batchTitle || "Koshuna",
      body: n.type === "batch_eta"
        ? `Новое время готовности: ${n.body}`
        : n.type === "new_follower"
          ? `${n.body || "Кто-то"} подписался на вас`
          : n.type === "followed_new_dish"
            ? `Новое блюдо от ${n.body}`
            : n.body || (PUSH_TEXT[n.type] ?? ""),
    },
    data: {
      orderId: String(n.orderId ?? ""),
      batchId: String(n.batchId ?? ""),
      followerId: String(n.followerId ?? ""),
      type: String(n.type ?? ""),
    },
  });
  // Drop tokens that are no longer valid.
  const dead = tokens.filter((_, i) => !res.responses[i].success &&
    /registration-token-not-registered|invalid-registration-token/.test(res.responses[i].error?.code ?? ""));
  if (dead.length) {
    await user.ref.update({ fcmTokens: admin.firestore.FieldValue.arrayRemove(...dead) });
  }
});

interface SubmitReviewRequest {
  orderId: string;
  rating: number;
  comment?: string;
}

/** Buyer rates the seller once, after the order is completed. */
export const submitReview = onCall<SubmitReviewRequest>(async (request) => {
  const uid = requireAuth(request.auth);
  const orderId = requireString(request.data.orderId, "orderId");
  const rating = request.data.rating;
  if (!Number.isInteger(rating) || rating < 1 || rating > 5) {
    throw new HttpsError("invalid-argument", "rating must be 1-5.");
  }
  const comment = String(request.data.comment ?? "").trim().slice(0, 500);

  const orderRef = db.collection(COLLECTIONS.orders).doc(orderId);
  const reviewRef = db.collection(COLLECTIONS.reviews).doc(orderId);
  await db.runTransaction(async (tx) => {
    const [orderSnap, reviewSnap] = await Promise.all([tx.get(orderRef), tx.get(reviewRef)]);
    if (!orderSnap.exists) throw new HttpsError("not-found", "Order not found.");
    const order = orderSnap.data()!;
    if (order.buyerId !== uid) throw new HttpsError("permission-denied", "Only the buyer can review.");
    if (order.status !== "completed") {
      throw new HttpsError("failed-precondition", "Only completed orders can be reviewed.");
    }
    if (reviewSnap.exists) throw new HttpsError("already-exists", "Already reviewed.");
    const sellerRef = db.collection(COLLECTIONS.users).doc(order.sellerId);
    tx.set(reviewRef, {
      orderId,
      sellerId: order.sellerId,
      buyerId: uid,
      buyerName: order.buyerName ?? "",
      batchTitle: order.batchTitle ?? "",
      rating,
      comment,
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.set(
      sellerRef,
      { ratingSum: FieldValue.increment(rating), ratingCount: FieldValue.increment(1) },
      { merge: true },
    );
  });
  return { ok: true };
});

/**
 * Permanently deletes the caller's account: profile (with blocks/favorites),
 * their dishes, and the Auth user. Reviews stay but lose the author's name.
 * Refused while the user has an order in progress.
 */
export const deleteAccount = onCall(async (request) => {
  const uid = requireAuth(request.auth);
  const active = ["pending", "accepted", "onTheWay"];
  for (const field of ["buyerId", "sellerId"]) {
    const open = await db
      .collection(COLLECTIONS.orders)
      .where(field, "==", uid)
      .where("status", "in", active)
      .limit(1)
      .get();
    if (!open.empty) {
      throw new HttpsError("failed-precondition", "You have an order in progress.");
    }
  }

  const batches = await db.collection(COLLECTIONS.batches).where("sellerId", "==", uid).get();
  for (const b of batches.docs) await db.recursiveDelete(b.ref);

  const reviews = await db.collection(COLLECTIONS.reviews).where("buyerId", "==", uid).get();
  await Promise.all(reviews.docs.map((r) => r.ref.update({ buyerName: "" })));

  for (const field of ["followerId", "sellerId"]) {
    const follows = await db.collection("follows").where(field, "==", uid).get();
    await Promise.all(follows.docs.map((f) => f.ref.delete()));
  }

  await db.recursiveDelete(db.collection(COLLECTIONS.users).doc(uid));
  await admin.auth().deleteUser(uid);
  return { ok: true };
});

/** Keeps the order's chat preview fresh and notifies the other party. */
export const onChatMessage = onDocumentCreated("orders/{orderId}/messages/{messageId}", async (event) => {
  const msg = event.data?.data();
  if (!msg) return;
  const orderRef = db.collection(COLLECTIONS.orders).doc(event.params.orderId);
  const order = (await orderRef.get()).data();
  if (!order) return;
  const text = String(msg.text ?? "").slice(0, 120) || (msg.imageUrl ? "📷" : "");
  await orderRef.update({
    lastMessageText: text,
    lastMessageAt: FieldValue.serverTimestamp(),
    lastMessageSenderId: msg.senderId,
  });
  const recipient = msg.senderId === order.buyerId ? order.sellerId : order.buyerId;
  await db.collection(COLLECTIONS.notifications).add({
    userId: recipient,
    type: "chat_message",
    orderId: event.params.orderId,
    batchTitle: order.batchTitle ?? "",
    body: text,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });
});
