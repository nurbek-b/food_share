// Security-rule tests. Run from this folder:
//   npm install && npm test        (needs the Firebase CLI + Java for the emulator)
const { test, before, after, beforeEach } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, setDoc, deleteDoc, updateDoc } = require('firebase/firestore');

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'food-share-260e6',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});
after(async () => env.cleanup());
beforeEach(async () => env.clearFirestore());

const follow = (uid, sellerId, extra = {}) => ({
  followerId: uid,
  sellerId,
  sellerName: 'Seller',
  ...extra,
});

test('a user can follow someone else', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertSucceeds(setDoc(doc(db, 'follows/alice_bob'), follow('alice', 'bob')));
});

test('a user cannot follow themselves', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'follows/alice_alice'), follow('alice', 'alice')));
});

test('follow doc id must be {follower}_{seller}', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'follows/whatever'), follow('alice', 'bob')));
});

test('cannot follow on behalf of someone else', async () => {
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(setDoc(doc(db, 'follows/carol_bob'), follow('carol', 'bob')));
});

test('signed-out users cannot follow', async () => {
  const db = env.unauthenticatedContext().firestore();
  await assertFails(setDoc(doc(db, 'follows/alice_bob'), follow('alice', 'bob')));
});

test('only the follower can unfollow', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'follows/alice_bob'), follow('alice', 'bob'));
  });
  await assertFails(deleteDoc(doc(env.authenticatedContext('bob').firestore(), 'follows/alice_bob')));
  await assertSucceeds(deleteDoc(doc(env.authenticatedContext('alice').firestore(), 'follows/alice_bob')));
});

test('a follow cannot be edited', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'follows/alice_bob'), follow('alice', 'bob'));
  });
  const db = env.authenticatedContext('alice').firestore();
  await assertFails(updateDoc(doc(db, 'follows/alice_bob'), { sellerName: 'x' }));
});

const batch = (sellerId) => ({
  sellerId,
  title: 'Plov',
  totalQuantity: 10,
  remainingQuantity: 10,
  reservedQuantity: 0,
  soldQuantity: 0,
  likesCount: 0,
  commentsCount: 0,
});

test('only the seller edits a dish, and never its stock counters', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'batches/b1'), batch('bob'));
  });
  const bob = env.authenticatedContext('bob').firestore();
  const alice = env.authenticatedContext('alice').firestore();
  await assertSucceeds(updateDoc(doc(bob, 'batches/b1'), { title: 'Better plov' }));
  await assertFails(updateDoc(doc(alice, 'batches/b1'), { title: 'Hacked' }));
  await assertFails(updateDoc(doc(bob, 'batches/b1'), { remainingQuantity: 99 }));
  await assertFails(updateDoc(doc(bob, 'batches/b1'), { totalQuantity: 99 }));
});

test('a dish can only be created by its seller with seeded stock', async () => {
  const bob = env.authenticatedContext('bob').firestore();
  await assertSucceeds(setDoc(doc(bob, 'batches/b2'), batch('bob')));
  await assertFails(setDoc(doc(bob, 'batches/b3'), batch('alice')));
  await assertFails(setDoc(doc(bob, 'batches/b4'), { ...batch('bob'), remainingQuantity: 3 }));
});
