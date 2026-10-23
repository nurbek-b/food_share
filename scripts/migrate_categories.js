// Maps legacy dish categories (main/other/...) to the new dish types.
// Dry run by default; pass --apply to write.
const admin = require('firebase-admin');
admin.initializeApp({ credential: admin.credential.applicationDefault() });
const db = admin.firestore();
const apply = process.argv.includes('--apply');
const TYPES = ['first','second','snack','soup','salad','pastry','cake','drink','dessert'];
function guess(title, old) {
  const t = (title || '').toLowerCase();
  if (/лагман|борщ|шорпо|бульон/.test(t)) return /суп|борщ|шорпо|бульон/.test(t) ? 'soup' : 'first';
  if (/суп/.test(t)) return 'soup';
  if (/салат/.test(t)) return 'salad';
  if (/торт|медовик|наполеон/.test(t)) return 'cake';
  if (/самса|пирож|булочк|лепешк|хлеб|пирог|выпечк/.test(t)) return 'pastry';
  if (old === 'main') return 'second';
  if (old === 'other') return 'second';
  return old;
}
(async () => {
  const snap = await db.collection('batches').get();
  let n = 0;
  for (const d of snap.docs) {
    const { title, category } = d.data();
    if (TYPES.includes(category)) continue;
    const next = guess(title, category);
    console.log(`${d.id}: ${title} [${category}] -> ${next}`);
    if (apply && TYPES.includes(next)) await d.ref.update({ category: next });
    n++;
  }
  console.log(`${n} docs${apply ? ' updated' : ' (dry run)'}`);
})();
