// Copies users/{uid}/favorites/{sellerId} into follows/{uid}_{sellerId}.
// Dry run by default; pass --apply to write.
const admin = require('firebase-admin');
admin.initializeApp({ credential: admin.credential.applicationDefault() });
const db = admin.firestore();
const apply = process.argv.includes('--apply');
(async () => {
  const snap = await db.collectionGroup('favorites').get();
  let n = 0;
  for (const d of snap.docs) {
    const followerId = d.ref.parent.parent.id;
    const sellerId = d.id;
    if (followerId === sellerId) continue;
    const data = d.data();
    console.log(`${followerId} -> ${sellerId} (${data.name || ''})`);
    if (apply) {
      await db.collection('follows').doc(`${followerId}_${sellerId}`).set({
        followerId,
        sellerId,
        sellerName: data.name || '',
        createdAt: data.createdAt || admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    n++;
  }
  console.log(`${n} follows${apply ? ' written' : ' (dry run)'}`);
})();
