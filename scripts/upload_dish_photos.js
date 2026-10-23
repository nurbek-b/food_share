'use strict';

/**
 * Gives every dish that has no photo one from scripts/dish_photos/.
 *
 * The photo is picked by a keyword in the dish title (see KEYS). Put your own
 * real photos into scripts/dish_photos/ with the same file names (plov.jpg,
 * manty.jpg, ...) and they are used instead of the bundled illustrations.
 *
 * Usage (from the project root):
 *   GOOGLE_APPLICATION_CREDENTIALS=./scripts/service-account.json \
 *     node scripts/upload_dish_photos.js            # dry run: only prints
 *   GOOGLE_APPLICATION_CREDENTIALS=./scripts/service-account.json \
 *     node scripts/upload_dish_photos.js --apply    # uploads + updates Firestore
 *   add --force to replace photos on dishes that already have one.
 */

const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const admin = require('firebase-admin');

const APPLY = process.argv.includes('--apply');
const FORCE = process.argv.includes('--force');
const BUCKET = 'food-share-260e6.firebasestorage.app';
const DIR = path.join(__dirname, 'dish_photos');

// keyword (lower-case, in the title) -> file name without extension
const KEYS = [
  ['плов', 'plov'],
  ['манты', 'manty'],
  ['лагман', 'lagman'],
  ['самса', 'samsa'],
  ['медовик', 'medovik'],
  ['пирожки', 'pirozhki'],
  ['пирожок', 'pirozhki'],
  ['машкичири', 'mashkichiri'],
  ['кичири', 'mashkichiri'],
  ['маш', 'mashkichiri'],
];

admin.initializeApp({ projectId: 'food-share-260e6', storageBucket: BUCKET });
const db = admin.firestore();
const bucket = admin.storage().bucket();

function pickFile(title) {
  const t = String(title || '').toLowerCase();
  for (const [kw, file] of KEYS) {
    if (t.includes(kw)) {
      const p = path.join(DIR, `${file}.jpg`);
      if (fs.existsSync(p)) return p;
    }
  }
  return null;
}

async function main() {
  const snap = await db.collection('batches').get();
  let done = 0, skipped = 0, noMatch = 0;
  for (const doc of snap.docs) {
    const b = doc.data();
    const has = Array.isArray(b.imageUrls) && b.imageUrls.length > 0;
    if (has && !FORCE) { skipped++; continue; }
    const file = pickFile(b.title);
    if (!file) { noMatch++; console.log(`  no photo for: ${b.title}`); continue; }
    console.log(`${APPLY ? 'upload' : 'would upload'}: ${b.title} <- ${path.basename(file)}`);
    if (!APPLY) { done++; continue; }
    const token = crypto.randomUUID();
    const dest = `batch_images/${b.sellerId}/${doc.id}.jpg`;
    await bucket.upload(file, {
      destination: dest,
      metadata: { contentType: 'image/jpeg', metadata: { firebaseStorageDownloadTokens: token } },
    });
    const url = `https://firebasestorage.googleapis.com/v0/b/${BUCKET}/o/${encodeURIComponent(dest)}?alt=media&token=${token}`;
    await doc.ref.update({ imageUrls: [url] });
    done++;
  }
  console.log(`\n${APPLY ? 'updated' : 'to update'}: ${done}, already had photo: ${skipped}, no matching photo: ${noMatch}`);
  if (!APPLY) console.log('Dry run. Re-run with --apply to write.');
}

main().catch((e) => { console.error(e); process.exit(1); });
