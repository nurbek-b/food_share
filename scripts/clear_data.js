'use strict';

/**
 * Wipes all Firestore data (users, batches + subcollections, orders,
 * notifications, chats...). Defaults to the emulator. With --real it asks for
 * confirmation first; add --auth to also delete all Auth users.
 *
 *   node scripts/clear_data.js
 *   GOOGLE_APPLICATION_CREDENTIALS=./sa.json node scripts/clear_data.js --real [--auth]
 */

const useReal = process.argv.includes('--real');
if (!useReal) {
  process.env.FIRESTORE_EMULATOR_HOST = process.env.FIRESTORE_EMULATOR_HOST || 'localhost:8080';
  process.env.FIREBASE_AUTH_EMULATOR_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST || 'localhost:9099';
}

const readline = require('readline');
const admin = require('firebase-admin');

admin.initializeApp({
  projectId: process.env.GCLOUD_PROJECT || (useReal ? 'food-share-260e6' : 'food-share-dev'),
});
const db = admin.firestore();

async function clear() {
  // recursiveDelete removes documents together with all their subcollections
  // (batches/{id}/comments|likes|private, ...).
  const roots = await db.listCollections();
  for (const col of roots) {
    await db.recursiveDelete(col);
    console.log(`  cleared ${col.id}`);
  }
  if (process.argv.includes('--auth')) {
    let token;
    do {
      const page = await admin.auth().listUsers(1000, token);
      await admin.auth().deleteUsers(page.users.map((u) => u.uid));
      token = page.pageToken;
    } while (token);
    console.log('  cleared auth users');
  }
}

function run() {
  clear().then(() => process.exit(0)).catch((e) => { console.error(e); process.exit(1); });
}

if (!useReal) run();
else {
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  rl.question('This permanently deletes ALL data in a REAL Firebase project. Type "yes": ', (a) => {
    rl.close();
    if (a.trim().toLowerCase() !== 'yes') { console.log('Aborted.'); process.exit(0); }
    run();
  });
}
