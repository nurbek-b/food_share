#!/usr/bin/env node
/**
 * Shrinks photos that were uploaded at full camera size (3–6 MB, 4000 px)
 * so the feed loads fast. Resizes in place: same path, same download URL
 * (the token is preserved), so nothing in Firestore needs to change.
 *
 *   cd scripts && npm install            # installs sharp
 *   # dry run (default): lists what would change
 *   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node optimize_storage_images.js
 *   # do it
 *   GOOGLE_APPLICATION_CREDENTIALS=./service-account.json node optimize_storage_images.js --apply
 *
 * Options: --max=1600 (longest side, px)  --quality=80  --min-kb=300
 *          --prefix=batch_images/  (repeatable; default: batch_images/, kitchen_photos/)
 * Only JPEG/PNG/WebP files bigger than --min-kb or wider than --max are touched.
 */
const admin = require('firebase-admin');
const sharp = require('sharp');

const BUCKET = 'food-share-260e6.firebasestorage.app';
const args = process.argv.slice(2);
const flag = (n, d) => {
  const a = args.find((x) => x.startsWith(`--${n}=`));
  return a ? a.split('=')[1] : d;
};
const APPLY = args.includes('--apply');
const MAX = parseInt(flag('max', '1600'), 10);
const QUALITY = parseInt(flag('quality', '80'), 10);
const MIN_BYTES = parseInt(flag('min-kb', '300'), 10) * 1024;
const prefixes = args.filter((a) => a.startsWith('--prefix=')).map((a) => a.split('=')[1]);
if (prefixes.length === 0) prefixes.push('batch_images/', 'kitchen_photos/');

admin.initializeApp({ projectId: 'food-share-260e6', storageBucket: BUCKET });
const bucket = admin.storage().bucket();

(async () => {
  let seen = 0, changed = 0, savedBytes = 0;
  for (const prefix of prefixes) {
    const [files] = await bucket.getFiles({ prefix });
    for (const file of files) {
      const type = file.metadata.contentType || '';
      if (!/^image\/(jpeg|png|webp)$/.test(type)) continue;
      seen++;
      const size = Number(file.metadata.size);
      const [buf] = await file.download();
      const img = sharp(buf, { failOn: 'none' }).rotate(); // bake in EXIF rotation
      const meta = await img.metadata();
      const tooWide = Math.max(meta.width || 0, meta.height || 0) > MAX;
      if (size < MIN_BYTES && !tooWide) continue;

      const out = await img
        .resize({ width: MAX, height: MAX, fit: 'inside', withoutEnlargement: true })
        .jpeg({ quality: QUALITY, mozjpeg: true })
        .toBuffer();
      if (out.length >= size) continue; // never make a file bigger

      console.log(
        `${APPLY ? 'RESIZE' : 'would resize'} ${file.name}: ` +
          `${(size / 1024).toFixed(0)} KB ${meta.width}x${meta.height} -> ${(out.length / 1024).toFixed(0)} KB`,
      );
      changed++;
      savedBytes += size - out.length;
      if (APPLY) {
        const custom = file.metadata.metadata || {}; // keeps firebaseStorageDownloadTokens
        await file.save(out, {
          contentType: 'image/jpeg',
          metadata: { cacheControl: 'public,max-age=31536000', metadata: custom },
        });
      }
    }
  }
  console.log(
    `\n${seen} images checked, ${changed} ${APPLY ? 'resized' : 'to resize'}, ` +
      `${(savedBytes / 1048576).toFixed(1)} MB ${APPLY ? 'saved' : 'would be saved'}.` +
      (APPLY ? '' : '\nDry run. Add --apply to do it.'),
  );
})().catch((e) => { console.error(e); process.exit(1); });
