'use strict';

/**
 * Seeds a handful of neighbours, sellers, and batches — enough to see the
 * feed, map, and batch-detail screens populated end to end.
 *
 * Defaults to the local emulator suite (matches `firebase.json`'s ports).
 * Run against a real project instead with:
 *   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node scripts/seed_data.js --real
 *
 * Usage:
 *   firebase emulators:start        # in one terminal
 *   node scripts/seed_data.js       # in another
 */

const useReal = process.argv.includes('--real');

// --extra N: add N more dishes (variants of the templates) so the endless feed
// has several pages to scroll, e.g. `node seed_data.js --real --extra 40`.
const extraIdx = process.argv.indexOf('--extra');
const EXTRA = extraIdx > -1 ? parseInt(process.argv[extraIdx + 1], 10) || 0 : 0;

if (!useReal) {
  process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';
  process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST || 'localhost:9099';
}

const admin = require('firebase-admin');
const { encodeGeohash, feedPrefixes } = require('./geohash');

admin.initializeApp({
  projectId: process.env.GCLOUD_PROJECT || (useReal ? 'food-share-260e6' : 'food-share-dev'),
});
const db = admin.firestore();
const auth = admin.auth();

// A tight cluster of coordinates around one "neighbourhood" (downtown SF)
// so the default 3km feed radius picks all of them up.
// Default: Bishkek. Override with e.g. `--at 40.924389,72.971475`.
const atIdx = process.argv.indexOf('--at');
const [AT_LAT, AT_LNG] =
  atIdx > -1 ? process.argv[atIdx + 1].split(',').map(Number) : [];
const CENTER =
  Number.isFinite(AT_LAT) && Number.isFinite(AT_LNG)
    ? { lat: AT_LAT, lng: AT_LNG }
    : { lat: 42.8746, lng: 74.5698 };
function jitter(base, meters) {
  const deg = meters / 111_000; // ~meters per degree of latitude
  return base + (Math.random() - 0.5) * 2 * deg;
}

const SELLERS = [
  { id: 'seller-aigul', name: 'Айгуль К.', bio: 'Домашний плов и манты.' },
  { id: 'seller-bakyt', name: 'Бакыт А.', bio: 'Лагман и самсы каждый день.' },
  { id: 'seller-nurzat', name: 'Нурзат Т.', bio: 'Выпечка и десерты.' },
];

const BUYERS = [
  { id: 'buyer-emil', name: 'Эмиль Б.' },
  { id: 'buyer-aida', name: 'Аида М.' },
];

const BATCH_TEMPLATES = [
  { title: 'Плов с говядиной', category: 'second', price: 250, qty: 8, seller: 0 },
  { title: 'Манты (6 шт.)', category: 'second', price: 300, qty: 10, seller: 0 },
  { title: 'Лагман домашний', category: 'first', price: 220, qty: 6, seller: 1 },
  { title: 'Самса с мясом', category: 'pastry', price: 80, qty: 20, seller: 1 },
  { title: 'Медовик', category: 'cake', price: 150, qty: 10, seller: 2 },
  { title: 'Пирожки с картошкой', category: 'pastry', price: 40, qty: 25, seller: 2 },
];

const PHONES = {
  'seller-aigul': '+996700000001', 'seller-bakyt': '+996700000002', 'seller-nurzat': '+996700000003',
  'buyer-emil': '+996700000011', 'buyer-aida': '+996700000012',
};

async function upsertAuthUser(uid, displayName) {
  try {
    await auth.getUser(uid);
  } catch {
    await auth.createUser({ uid, displayName, phoneNumber: PHONES[uid] });
  }
}

async function seed() {
  console.log(`Seeding ${useReal ? 'REAL project' : 'emulator'}...`);

  const now = admin.firestore.Timestamp.now();

  for (const s of SELLERS) {
    await upsertAuthUser(s.id, s.name);
    const lat = jitter(CENTER.lat, 400);
    const lng = jitter(CENTER.lng, 400);
    await db.collection('users').doc(s.id).set({
      name: s.name,
      phone: PHONES[s.id],
      isSellerMode: true,
      bio: s.bio,
      kitchenPhotoUrls: [],
      address: 'Бишкек, 7 мкр',
      latitude: lat,
      longitude: lng,
      geohash: encodeGeohash(lat, lng),
      fcmTokens: [],
      createdAt: now,
    }, { merge: true });
    console.log(`  user: ${s.id}`);
  }

  for (const b of BUYERS) {
    await upsertAuthUser(b.id, b.name);
    await db.collection('users').doc(b.id).set({
      name: b.name,
      phone: PHONES[b.id],
      isSellerMode: false,
      kitchenPhotoUrls: [],
      fcmTokens: [],
      createdAt: now,
    }, { merge: true });
    console.log(`  user: ${b.id}`);
  }

  const templates = [...BATCH_TEMPLATES];
  for (let i = 0; i < EXTRA; i++) {
    const base = BATCH_TEMPLATES[i % BATCH_TEMPLATES.length];
    templates.push({ ...base, title: `${base.title} №${i + 2}` });
  }

  let n = 0;
  for (const t of templates) {
    const seller = SELLERS[t.seller];
    // Spread createdAt so the newest-first feed has a stable order; mark a few
    // dishes sold out / paused to exercise the "unavailable" badge.
    const createdAt = admin.firestore.Timestamp.fromMillis(Date.now() - n * 90 * 1000);
    const soldOut = n % 7 === 6;
    const paused = n % 11 === 10;
    n++;
    const lat = jitter(CENTER.lat, 400);
    const lng = jitter(CENTER.lng, 400);
    const cookedAt = admin.firestore.Timestamp.fromMillis(Date.now() - Math.random() * 3 * 60 * 60 * 1000);

    const ref = await db.collection('batches').add({
      sellerId: seller.id,
      sellerName: seller.name,
      sellerPhotoUrl: null,
      title: t.title,
      description: `Домашнее блюдо от ${seller.name}.`,
      imageUrls: [],
      videoUrls: [],
      price: t.price,
      totalQuantity: t.qty,
      remainingQuantity: soldOut ? 0 : t.qty,
      reservedQuantity: 0,
      soldQuantity: soldOut ? t.qty : 0,
      status: soldOut ? 'soldOut' : paused ? 'paused' : 'available',
      category: t.category,
      cookedAt,
      availabilityTime: cookedAt,
      pickupStart: cookedAt,
      pickupEnd: admin.firestore.Timestamp.fromMillis(Date.now() + 3 * 3600 * 1000),
      latitude: lat,
      longitude: lng,
      geohash: encodeGeohash(lat, lng),
      geoPrefixes: feedPrefixes(encodeGeohash(lat, lng)),
      buildingId: null,
      likesCount: 0,
      commentsCount: 0,
      createdAt,
    });
    await ref.collection('private').doc('pickup').set({ place: `${seller.name}: Бишкек, 7 мкр, дом 12, кв. 34` });
    console.log(`  batch: ${t.title} (${ref.id})`);
  }

  console.log('Done.');
}

seed()
  .then(() => process.exit(0))
  .catch((err) => {
    console.error(err);
    process.exit(1);
  });
