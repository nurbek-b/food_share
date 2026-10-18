'use strict';

/**
 * One-off migration: adds the `geoPrefixes` field (geohash prefixes of length
 * 3..6) to batches created before the paged feed existed. The feed queries
 * `geoPrefixes` with array-contains-any, so batches without it never show up.
 *
 *   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node backfill_geo_prefixes.js --real
 *
 * Without --real it targets the local emulator. Safe to run repeatedly.
 */

const useReal = process.argv.includes('--real');
if (!useReal) {
  process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';
}

const admin = require('firebase-admin');
const { feedPrefixes } = require('./geohash');

admin.initializeApp({
  projectId: process.env.GCLOUD_PROJECT || (useReal ? 'food-share-260e6' : 'food-share-dev'),
});
const db = admin.firestore();

async function main() {
  const snap = await db.collection('batches').get();
  let updated = 0;
  let skipped = 0;
  let batch = db.batch();
  let pending = 0;

  for (const doc of snap.docs) {
    const data = doc.data();
    const wanted = feedPrefixes(data.geohash || '');
    const current = data.geoPrefixes;
    if (wanted.length === 0 || (Array.isArray(current) && current.join() === wanted.join())) {
      skipped++;
      continue;
    }
    batch.update(doc.ref, { geoPrefixes: wanted });
    updated++;
    if (++pending === 400) {
      await batch.commit();
      batch = db.batch();
      pending = 0;
    }
  }
  if (pending > 0) await batch.commit();
  console.log(`Backfill done: ${updated} updated, ${skipped} already fine (of ${snap.size}).`);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
