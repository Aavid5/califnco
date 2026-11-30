# Califnco Water Store — Round 1 Submission

E-commerce app for water purifiers, dispensers, pumps, filters and spares, with Customer, Dealer and Admin roles, plus an n8n workflow that posts one AI-generated product to Instagram every day.

All services run on free tiers (₹0).

## Repository layout

| Folder | What it is |
|---|---|
| `flutter_app/` | Android app (Flutter, Riverpod) for Customer and Dealer |
| `admin_panel/` | Admin panel (Next.js, Firebase) — deploy on Vercel |
| `firebase/` | Firestore security rules and indexes |
| `scripts/` | `seed_products.js` (55 products) and `make_admin.js` |
| `data/` | `products.json` / `products.csv` (55 items, retail + dealer price) |
| `n8n/` | Instagram automation workflow + docker-compose (n8n, WAHA) |

## Architecture

```
Flutter app ──┐                      ┌── Admin panel (Next.js, Vercel)
 (customer/   ├──► Firebase Auth ◄───┤    live orders / dealers / service desk
  dealer)     │    Firestore  ◄──────┘    (onSnapshot = real-time sync)
              └──► Razorpay (test), OpenStreetMap, EmailJS, TextBee, FCM

n8n (Docker) ──► Firestore REST (product) ──► Gemini (caption + hashtags)
             ──► Hugging Face (image) ──► Cloudinary (public URL) ──► Instagram Graph API
```

## Firestore data model

```
users/{uid}            name, email, phone, role (customer|dealer|admin),
                       dealerStatus (none|pending|approved|rejected), address, fcmToken
products/{id}          name, category, description, imageUrl, retailPrice, dealerPrice, stock
orders/{id}            userId, userName, userRole, items[{productId,name,qty,price}], total,
                       status (placed|confirmed|shipped|delivered|cancelled),
                       paymentId, paymentMethod, address, lat, lng, createdAt
serviceRequests/{id}   userId, type, productName, issue, preferredDate, address,
                       status (open|in_progress|resolved|cancelled), createdAt
```

## Roles

- **Customer**: browses catalog at retail price, cart, checkout (Razorpay test / COD), order history, service booking, profile.
- **Dealer**: signs up with "Register as Dealer" (status `pending`). Once an admin approves, the app shows `dealerPrice` (wholesale) instead of `retailPrice`, with a 5-unit minimum per line for bulk orders.
- **Admin**: signs in to the web panel. Sees orders live, changes order status, approves/rejects dealers, manages service requests.

## Free-tool choices

| Need | Used | Notes |
|---|---|---|
| Auth + DB | Firebase Auth + Firestore (Spark) | |
| Push | Firebase FCM | token stored on user doc |
| Payments | Razorpay test mode (`rzp_test_`) | no KYC |
| Maps | OpenStreetMap tiles via `flutter_map` | no API key / card |
| Email / SMS | EmailJS / TextBee | called from the app after an order |
| Product images | Cloudinary (unsigned preset) | Firebase Storage is not free |
| Automation | n8n in Docker | `n8n/instagram_daily_post.json` |
| Product source for automation | Firestore REST (instead of Google Sheets) | Same catalog as the app, no extra OAuth setup, one source of truth |

## Run it

See `SETUP_CHECKLIST_HINGLISH.md` for the step-by-step order. Short version:

```bash
# 1. Firebase: create project, enable Email/Password auth + Firestore + Cloud Messaging
cd firebase && firebase deploy --only firestore          # rules + indexes

# 2. Seed data
cd scripts && npm install && npm run seed                # 55 products
npm run make-admin -- admin@example.com                  # after creating that user in Auth

# 3. Admin panel
cd admin_panel && cp .env.example .env.local && npm install && npm run dev

# 4. Flutter app
flutter create purifier_app && cp -r flutter_app/lib flutter_app/pubspec.yaml purifier_app/
cd purifier_app && flutterfire configure && flutter pub get && flutter run

# 5. Automation
cd n8n && docker compose up -d      # open localhost:5678, import the workflow, edit the Config node
```

## Known limitations (honest list)

- Dealer pricing and totals are computed in the client. A production version would compute prices in a Cloud Function so a modified client cannot change them.
- Emails/SMS are sent from the client after the order is created; failures are swallowed so they never block an order.
- Product images must be uploaded to Cloudinary and the URLs filled into `data/products.csv` (the app shows a neutral placeholder until then).
