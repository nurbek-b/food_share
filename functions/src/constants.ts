/**
 * Mirrors lib/core/constants/firestore_paths.dart and
 * lib/core/constants/app_constants.dart — keep both sides in sync.
 */
export const COLLECTIONS = {
  users: "users",
  batches: "batches",
  comments: "comments",
  likes: "likes",
  orders: "orders",
  notifications: "notifications",
  reviews: "reviews",
} as const;

/** Subcollection of a batch holding data only the seller may read. */
export const BATCH_PRIVATE = "private";
export const BATCH_PRIVATE_PICKUP_DOC = "pickup";

/** Order lifecycle timers (product rules, see docs/ORDER_LIFECYCLE.md). */
export const SELLER_RESPONSE_MINUTES = 10;
export const SELLER_EXTENSION_MINUTES = 10; // one extension only
export const BUYER_GO_MINUTES = 15; // time to press "Иду" after acceptance
export const AUTO_COMPLETE_HOURS = 2; // after the end of the pickup window

export const OrderStatus = {
  pending: "pending",
  accepted: "accepted",
  declined: "declined",
  onTheWay: "onTheWay",
  completed: "completed",
  cancelled: "cancelled",
  expired: "expired",
  noShow: "noShow",
} as const;
export type OrderStatusValue = (typeof OrderStatus)[keyof typeof OrderStatus];
