// Uploads data/products.json to Firestore (collection "products").
//
// Usage:
//   1. Firebase console > Project settings > Service accounts > Generate new private key
//      Save it as scripts/serviceAccountKey.json  (NEVER commit this file)
//   2. cd scripts && npm install && npm run seed
//
// To use real images: put Cloudinary/ImgBB URLs in the "imageUrl" column of
// data/products.csv, then run:  node seed_products.js --csv
const fs = require("fs");
const path = require("path");
const admin = require("firebase-admin");

admin.initializeApp({
  credential: admin.credential.cert(require("./serviceAccountKey.json")),
});
const db = admin.firestore();

function parseCsv(text) {
  // Minimal CSV parser that handles quoted fields
  const rows = [];
  let row = [], cell = "", q = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (q) {
      if (c === '"' && text[i + 1] === '"') { cell += '"'; i++; }
      else if (c === '"') q = false;
      else cell += c;
    } else if (c === '"') q = true;
    else if (c === ",") { row.push(cell); cell = ""; }
    else if (c === "\n" || c === "\r") {
      if (c === "\r" && text[i + 1] === "\n") i++;
      row.push(cell); cell = "";
      if (row.length > 1) rows.push(row);
      row = [];
    } else cell += c;
  }
  if (cell || row.length) { row.push(cell); rows.push(row); }
  return rows;
}

function loadProducts() {
  if (process.argv.includes("--csv")) {
    const [head, ...rest] = parseCsv(fs.readFileSync(path.join(__dirname, "../data/products.csv"), "utf8"));
    return rest.map((r) => {
      const o = Object.fromEntries(head.map((h, i) => [h.trim(), r[i]]));
      return { ...o, retailPrice: Number(o.retailPrice), dealerPrice: Number(o.dealerPrice), stock: Number(o.stock) };
    });
  }
  return JSON.parse(fs.readFileSync(path.join(__dirname, "../data/products.json"), "utf8"));
}

(async () => {
  const products = loadProducts();
  const batch = db.batch();
  for (const p of products) {
    const { id, ...data } = p;
    batch.set(db.collection("products").doc(id), data, { merge: true });
  }
  await batch.commit();
  console.log(`Seeded ${products.length} products.`);
})().catch((e) => { console.error(e); process.exit(1); });
