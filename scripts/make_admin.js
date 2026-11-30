// Makes an existing Firebase Auth user an admin.
// 1. Create the user first (Firebase console > Authentication > Add user, or sign up in the app)
// 2. node make_admin.js admin@example.com
const admin = require("firebase-admin");

admin.initializeApp({
  credential: admin.credential.cert(require("./serviceAccountKey.json")),
});

(async () => {
  const email = process.argv[2];
  if (!email) throw new Error("Usage: node make_admin.js <email>");
  const user = await admin.auth().getUserByEmail(email);
  await admin.firestore().collection("users").doc(user.uid).set(
    { name: "Admin", email, role: "admin", dealerStatus: "none", phone: "", address: "" },
    { merge: true }
  );
  console.log(`${email} (${user.uid}) is now an admin.`);
})().catch((e) => { console.error(e.message); process.exit(1); });
