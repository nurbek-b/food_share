'use strict';

/**
 * Fills the new dish parameters (ingredients, calories per 100 g, portion
 * weight, dietary tags, allergens, add-ons, delivery radius/fee) on existing
 * dishes. The dish is recognised by a keyword in its title (see DISHES); dishes
 * that already have ingredients are skipped unless --force is given.
 *
 * Usage (from the project root):
 *   GOOGLE_APPLICATION_CREDENTIALS=./scripts/service-account.json \
 *     node scripts/fill_dish_details.js            # dry run: only prints
 *   GOOGLE_APPLICATION_CREDENTIALS=./scripts/service-account.json \
 *     node scripts/fill_dish_details.js --apply    # writes to Firestore
 *   add --force to overwrite dishes that already have details.
 */

const admin = require('firebase-admin');

const APPLY = process.argv.includes('--apply');
const FORCE = process.argv.includes('--force');

// Tag keys: halal, vegetarian, vegan, glutenFree, lactoseFree, sugarFree
// Allergen keys: gluten, milk, eggs, nuts, peanuts, fish, shellfish, soy, sesame
const DISHES = [
  {
    keyword: 'плов',
    ingredients: 'Говядина, рис девзира, морковь, лук, растительное масло, чеснок, зира, соль',
    caloriesPer100g: 190, portionGrams: 350,
    dietaryTags: ['halal'], allergens: [],
    addons: [{ name: 'Салат ачик-чучук', price: 60 }, { name: 'Лепёшка', price: 30 }],
    delivery: { radiusKm: 3, fee: 50 },
  },
  {
    keyword: 'манты',
    ingredients: 'Говяжий фарш, лук, курдючный жир, тесто (мука, вода, соль), зира, чёрный перец',
    caloriesPer100g: 210, portionGrams: 300,
    dietaryTags: ['halal'], allergens: ['gluten'],
    addons: [{ name: 'Сметана', price: 30 }, { name: 'Катык', price: 40 }],
    delivery: { radiusKm: 3, fee: 50 },
  },
  {
    keyword: 'лагман',
    ingredients: 'Лапша ручной работы, говядина, болгарский перец, морковь, редька, лук, томаты, чеснок, зелень',
    caloriesPer100g: 120, portionGrams: 450,
    dietaryTags: ['halal'], allergens: ['gluten', 'eggs'],
    addons: [{ name: 'Лепёшка', price: 30 }, { name: 'Острая аджика', price: 20 }],
    delivery: { radiusKm: 2, fee: 40 },
  },
  {
    keyword: 'самса',
    ingredients: 'Слоёное тесто, говядина, курдючный жир, лук, соль, перец, кунжут',
    caloriesPer100g: 290, portionGrams: 120,
    dietaryTags: ['halal'], allergens: ['gluten', 'sesame'],
    addons: [{ name: 'Сметана', price: 25 }],
    delivery: null,
  },
  {
    keyword: 'медовик',
    ingredients: 'Мука, мёд, сметана, сливочное масло, яйца, сахар, сода',
    caloriesPer100g: 410, portionGrams: 140,
    dietaryTags: ['vegetarian'], allergens: ['gluten', 'milk', 'eggs'],
    addons: [{ name: 'Подарочная коробка', price: 30 }],
    delivery: { radiusKm: 3, fee: 50 },
  },
  {
    keyword: 'пирожк',
    ingredients: 'Дрожжевое тесто (мука, молоко, дрожжи, яйцо), картофель, лук, сливочное масло, соль',
    caloriesPer100g: 230, portionGrams: 80,
    dietaryTags: ['vegetarian'], allergens: ['gluten', 'milk', 'eggs'],
    addons: [{ name: 'Сметана', price: 25 }],
    delivery: null,
  },
];

admin.initializeApp({ projectId: 'food-share-260e6' });
const db = admin.firestore();

function pick(title) {
  const t = String(title || '').toLowerCase();
  return DISHES.find((d) => t.includes(d.keyword)) || null;
}

async function main() {
  const snap = await db.collection('batches').get();
  let done = 0, skipped = 0;
  const unmatched = [];
  for (const doc of snap.docs) {
    const b = doc.data();
    if (b.ingredients && !FORCE) { skipped++; continue; }
    const d = pick(b.title);
    if (!d) { unmatched.push(b.title); continue; }
    const update = {
      ingredients: d.ingredients,
      caloriesPer100g: d.caloriesPer100g,
      portionGrams: d.portionGrams,
      dietaryTags: d.dietaryTags,
      allergens: d.allergens,
      addons: d.addons,
      deliveryAvailable: !!d.delivery,
      deliveryRadiusKm: d.delivery ? d.delivery.radiusKm : null,
      deliveryFee: d.delivery ? d.delivery.fee : 0,
    };
    console.log(`${APPLY ? 'update' : 'would update'}: ${b.title}`);
    if (APPLY) await doc.ref.update(update);
    done++;
  }
  console.log(`\n${APPLY ? 'updated' : 'to update'}: ${done}, already filled: ${skipped}, no match: ${unmatched.length}`);
  for (const t of unmatched) console.log(`  no match (fill in the app): ${t}`);
  if (!APPLY) console.log('Dry run. Re-run with --apply to write.');
}

main().catch((e) => { console.error(e); process.exit(1); });
