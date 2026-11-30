# Setup Checklist (Hinglish) — sirf wo kaam jo tumhe khud karne hain

Deadline: **2 Dec 2026, 11:59 PM IST**. Order mein karo, har step ke baad test karo.

## Din 1 (30 Nov) — Backend + App chalana

### 1. Firebase (20 min)
- [ ] console.firebase.google.com → naya project (Spark plan, free)
- [ ] Authentication → Sign-in method → **Email/Password** ON
- [ ] Firestore Database → Create (production mode, region `asia-south1`)
- [ ] Project settings → **Web app (</>)** add karo → config copy karo (admin panel ke liye)
- [ ] Terminal: `npm i -g firebase-tools && firebase login`
- [ ] `cd firebase && firebase use --add` (apna project chuno) → `firebase deploy --only firestore`
  (rules + indexes deploy ho jayenge; indexes ke bina Orders screen error dega)

### 2. Products + Admin user (15 min)
- [ ] Project settings → Service accounts → **Generate new private key** → `scripts/serviceAccountKey.json` naam se save karo (kabhi GitHub par mat daalna)
- [ ] `cd scripts && npm install && npm run seed` → Firestore mein 55 products aa jayenge
- [ ] Authentication → Add user (admin ka email/password)
- [ ] `npm run make-admin -- tumhara-admin@email.com`

### 3. Flutter app (45 min)
```bash
flutter create purifier_app
cp -r flutter_app/lib flutter_app/pubspec.yaml purifier_app/   # lib + pubspec replace karo
rm -rf purifier_app/test      # default test MyApp ko refer karta hai, hata do
cd purifier_app
dart pub global activate flutterfire_cli
flutterfire configure        # firebase_options.dart generate karta hai
flutter pub get
```
- [ ] `android/app/build.gradle` mein `minSdkVersion 23` karo (Firebase ke liye)
- [ ] `android/app/src/main/AndroidManifest.xml` mein add karo:
  `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` permissions
- [ ] `lib/core/config.dart` mein Razorpay test key (`rzp_test_...`), EmailJS aur TextBee keys daalo
- [ ] `flutter run` → signup (customer) → catalog dikhna chahiye
- [ ] **Kuch error aaye to mujhe paste kar do** — ye code yahan compile-test nahi hua (Flutter yahan installed nahi tha), to chhoti-moti fix lag sakti hain.

### 4. Product images — SABSE ZAROORI (marks: 15)
Images product ke **naam se match** honi chahiye. `data/image_prompts.txt` mein har product ka image-generation prompt hai.
- [ ] Cloudinary free account → Settings → Upload → **unsigned upload preset** banao
- [ ] 55 images banao (Gemini/Hugging Face/koi bhi free tool) ya real product photos lo
- [ ] Cloudinary par upload karo (naam = product `id`, jaise `aquapure-ro-uv-water-purifier-8l`)
- [ ] URLs `data/products.csv` ke `imageUrl` column mein paste karo
- [ ] `cd scripts && node seed_products.js --csv`

## Din 2 (1 Dec) — Admin panel, payments, notifications

### 5. Admin panel → Vercel (30 min)
- [ ] `cd admin_panel && cp .env.example .env.local` → Firebase web config bharo
- [ ] `npm install && npm run dev` → localhost:3000 par admin login test karo
- [ ] Code GitHub par push karo → vercel.com → Import → **Environment Variables mein wahi 6 keys daalo** → Deploy
- [ ] Firebase → Authentication → Settings → **Authorized domains** mein `tumhara-app.vercel.app` add karo (nahi karoge to login fail)

### 6. Razorpay / EmailJS / TextBee (45 min)
- [ ] Razorpay dashboard → **Test Mode** → API keys → `rzp_test_...` key `config.dart` mein
- [ ] Test payment: card `4111 1111 1111 1111`, koi bhi future expiry, CVV 123
- [ ] EmailJS: service + template banao (variables: `to_email`, `to_name`, `order_id`, `total`)
- [ ] TextBee: textbee.dev par account, Android phone register karo, API key + device id
- [ ] Firebase Console → Cloud Messaging → test notification bhejo (app mein FCM token user doc mein save hota hai)

### 7. Dealer flow test
- [ ] Naya account banao "Register as Dealer" ON ke saath → app mein "pending" banner
- [ ] Admin panel → Dealers → **Approve** → app mein wholesale prices dikhne chahiye

## Din 3 (2 Dec) — Automation + Recording + Submit

### 8. Instagram automation (1-2 ghante — ISE JALDI SHURU KARO)
- [ ] Instagram account → **Business/Creator** banao, Facebook Page se link karo
- [ ] developers.facebook.com → App banao → Instagram Graph API / Facebook Login
  permissions: `instagram_basic`, `instagram_content_publish`, `pages_show_list`, `pages_read_engagement`
- [ ] Graph API Explorer se **long-lived Page access token** lo aur Instagram Business Account ID nikalo
  (`GET /me/accounts` → page → `?fields=instagram_business_account`)
- [ ] Gemini API key: aistudio.google.com
- [ ] Hugging Face: huggingface.co/settings/tokens (read token)
- [ ] `cd n8n && docker compose up -d` → localhost:5678
- [ ] Workflow import: `instagram_daily_post.json`
- [ ] **Config node** mein saari keys bharo (ek hi jagah edit karna hai)
- [ ] "Execute Workflow" dabao → Instagram par post aani chahiye → phir **Active** ON karo (daily 10 AM IST)
- [ ] Docker/laptop 24x7 on rakhna padega scheduled run ke liye, ya free VM par chalao

Agar koi free tier badal gaya ho to doc kehta hai: alternative use karo aur **batao kya aur kyun**. Template:
> "Hugging Face free inference unavailable → Pollinations.ai (free, no key) for image generation. Reason: same result at zero cost."
> "Google Sheets ki jagah Firestore REST se product pick kiya, kyunki wahi catalog app mein hai (single source of truth), extra OAuth nahi."

Bonus (WhatsApp Status via WAHA, +10): `docker compose` mein WAHA already hai (localhost:3000). Secondary number se QR scan karo, phir n8n mein ek HTTP node WAHA ke status endpoint par jodo. Ye main nahi bana paya — chaho to alag se banwa lo, par pehle mandatory cheezein poori karo.

### 9. Screen recording (15 min) — MANDATORY
Ek hi continuous recording, 3 cheezein side-by-side:
1. Phone screen (scrcpy / emulator) — app mein product add to cart → checkout → Razorpay test pay → order placed
2. Admin panel (Vercel URL) — wahi order **apne aap** dikhe (refresh mat karo)
3. Firebase console → Firestore → `orders` — wahi document dikhe
- [ ] Beech mein admin se status "confirmed" karo → app ke Order history mein status badalta dikhao
- [ ] Recording Google Drive par upload → **"Anyone with the link can view"**

### 10. Submit
- [ ] Invitation email wala Round 1 Submission Form
- [ ] Links: GitHub repo, APK (Drive), Vercel admin URL, admin login credentials, recording link, Instagram profile link, n8n workflow JSON
- [ ] Sab links "Anyone with the link can view" check karo (incognito window mein khol ke)
- [ ] **11:59 PM se kaafi pehle submit karo** (target: 9 PM)

## Agar time kam pade — priority
1. Core app + admin + Firestore sync (30 marks) + recording
2. Instagram automation (25 marks)
3. Images (15 marks)
4. Razorpay, Firebase FCM, Maps, Email/SMS
5. Bonus sabse last
