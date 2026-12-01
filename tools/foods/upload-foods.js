// Uploads foods.json to the Firestore "foods" collection.
//
// Setup (once):
//   cd tools/foods
//   npm install
//   Put the service account key here as serviceAccountKey.json
//   (Firebase console → Project settings → Service accounts → Generate new private key).
//   NEVER commit that file — it's in .gitignore.
//
// Run:
//   npm run check     → validates foods.json and prints what would be uploaded (no key needed)
//   npm run upload    → uploads to Firestore
//
// Re-running is safe: each food is written by its id, so it's updated, not duplicated.

const fs = require('fs');
const path = require('path');

const DRY_RUN = process.argv.includes('--dry-run');
const KEY_PATH = path.join(__dirname, 'serviceAccountKey.json');
const PROJECT_ID = 'smartplate-1dfa5';
const VALID_UNITS = ['g', 'ml'];
const BATCH_LIMIT = 500; // Firestore max writes per batch

const foods = JSON.parse(fs.readFileSync(path.join(__dirname, 'foods.json'), 'utf8'));

// ---------- 1. Validate ----------
const errors = [];
const seenIds = new Set();
const isNum = (v) => typeof v === 'number' && Number.isFinite(v) && v >= 0;

foods.forEach((f, i) => {
  const where = `#${i} (${f.id ?? 'no id'})`;
  if (!f.id || typeof f.id !== 'string' || f.id.includes('/')) errors.push(`${where}: bad id`);
  if (seenIds.has(f.id)) errors.push(`${where}: duplicate id`);
  seenIds.add(f.id);
  if (!f.nameAr?.trim()) errors.push(`${where}: missing nameAr`);
  if (!f.nameEn?.trim()) errors.push(`${where}: missing nameEn`);
  if (!isNum(f.servingQty) || f.servingQty === 0) errors.push(`${where}: servingQty must be > 0`);
  if (!VALID_UNITS.includes(f.unit)) errors.push(`${where}: unit must be one of ${VALID_UNITS}`);
  for (const k of ['calories', 'protein', 'carbs', 'fat']) {
    if (!isNum(f[k])) errors.push(`${where}: ${k} must be a number >= 0`);
  }
  // Optional named portions, e.g. { "nameAr": "رغيف", "nameEn": "loaf", "size": 90 }
  // "size" is in the food's unit (g or ml).
  if (f.portions !== undefined) {
    if (!Array.isArray(f.portions)) {
      errors.push(`${where}: portions must be a list`);
    } else {
      f.portions.forEach((p, j) => {
        if (!p?.nameAr?.trim() || !p?.nameEn?.trim()) errors.push(`${where}: portion #${j} needs nameAr and nameEn`);
        if (!isNum(p?.size) || p.size === 0) errors.push(`${where}: portion #${j} size must be > 0`);
      });
    }
  }
});

if (errors.length) {
  console.error(`foods.json has ${errors.length} problem(s):\n  ` + errors.join('\n  '));
  process.exit(1);
}

// ---------- 2. Convert to the Firestore shape (see docs/data-model.md) ----------
function toFirestoreDoc(f) {
  return {
    nameEn: f.nameEn.trim(),
    nameAr: f.nameAr.trim(),
    servingSize: f.servingQty,
    servingUnit: f.unit,
    perServing: {
      calories: f.calories,
      proteinG: f.protein,
      carbsG: f.carbs,
      fatG: f.fat,
    },
    portions: (f.portions ?? []).map((p) => ({
      nameAr: p.nameAr.trim(),
      nameEn: p.nameEn.trim(),
      size: p.size,
    })),
    verified: f.needsReview !== true,
    source: f.source ?? 'unknown',
  };
}

const docs = foods.map((f) => ({ id: f.id, data: toFirestoreDoc(f) }));
const toReview = docs.filter((d) => !d.data.verified).length;
console.log(`foods.json OK: ${docs.length} foods (${toReview} marked needsReview).`);

if (DRY_RUN) {
  console.log('Dry run — nothing uploaded. First item would be:');
  console.log(JSON.stringify(docs[0], null, 2));
  process.exit(0);
}

// ---------- 3. Upload ----------
if (!fs.existsSync(KEY_PATH)) {
  console.error(`Missing ${KEY_PATH}\nDownload it from Firebase console → Project settings → Service accounts.`);
  process.exit(1);
}

const admin = require('firebase-admin');
const key = require(KEY_PATH);
if (key.project_id !== PROJECT_ID) {
  console.error(`Key is for project "${key.project_id}", expected "${PROJECT_ID}". Stopping.`);
  process.exit(1);
}

admin.initializeApp({ credential: admin.credential.cert(key) });
const db = admin.firestore();

(async () => {
  for (let start = 0; start < docs.length; start += BATCH_LIMIT) {
    const batch = db.batch();
    for (const { id, data } of docs.slice(start, start + BATCH_LIMIT)) {
      // set() without merge: the document becomes exactly what's in foods.json,
      // so renamed/removed fields don't linger.
      batch.set(db.collection('foods').doc(id), {
        ...data,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }
  console.log(`Uploaded ${docs.length} foods to ${PROJECT_ID}/foods.`);
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
