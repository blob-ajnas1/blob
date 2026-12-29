# BLOB — Store Launch & Backend Checklist

This checklist separates what is **already done in the repository** from the
**account / platform steps** required before publishing to the Google Play
Store and Apple App Store.

## 1. Google Play Store Readiness

### Done in repo
- [x] Adaptive Android launcher icon and web icons updated to the new BLOB logo (`PR #7`).
- [x] Removed restricted `RECEIVE_SMS` permission from `android/app/src/main/AndroidManifest.xml` (Google Play rejects non-default-SMS apps that request `RECEIVE_SMS`).
- [x] Release signing hook in `android/app/build.gradle.kts` reads gitignored `android/key.properties`.
- [x] Proguard config file present (`android/app/proguard-rules.pro`).

### Still needed from you (outside GitHub)
- [ ] **Confirm package ID (`applicationId`):** currently `com.agrimarket.market`. You cannot change this after your first Play Store upload.
- [ ] **Generate a release keystore** (`release-key.jks`) and store it safely offline + create `android/key.properties` (never commit either file).
- [ ] **Switch Razorpay to live mode:** `config/payments.json` currently uses a **test key** (`rzp_test_...`).
- [ ] **Build a signed App Bundle (`.aab`)** instead of a debug-signed `.apk`.
- [ ] **Play Console requirements:** \$25 one-time developer account, Privacy Policy URL, Data Safety form, content rating, store screenshots, and 12+ testers closed-testing period (for new personal accounts).

## 2. Apple App Store Readiness

### Current gap
- [ ] **No `ios/` folder exists yet.** Generate it with `flutter create --platforms=ios .` on a machine with Flutter, then add:
  - App icons matching `docs/branding/blob-logo-mark.svg`
  - Bundle ID matching your Apple Developer account
  - Privacy descriptions in `ios/Runner/Info.plist` (location/camera/etc. if used)
- [ ] **Build & signing require macOS + Xcode** (or a cloud macOS runner such as GitHub Actions `macos-latest` or Codemagic).
- [ ] **Apple Developer Program** (\$99/year) + App Store Connect listing, Privacy Policy URL, and App Privacy answers.

## 3. Supabase Database

### Done in repo
- [x] `config/supabase.json` configured with your project URL and publishable key.
- [x] Connection test table (`supabase/001_connection_test.sql`) wired into the admin card.
- [x] Core schema drafted in `supabase/002_core_schema.sql` (`profiles`, `listings`, `jobs`, `job_applications`, `student_profiles`, `daily_progress`, `get_learner_counts()` RPC, and RLS policies).

### Still needed from you
- [ ] Open your **Supabase Dashboard -> SQL Editor**, paste and run `supabase/002_core_schema.sql`.
- [ ] Decide on **authentication** (Supabase Phone Auth / SMS / WhatsApp webhook) so users get real `auth.uid()` sessions across devices.
- [ ] Migrate controller reads/writes from local-only `Hive` boxes (`lib/data/local_db.dart`) to sync with Supabase tables.

## 4. OTP Delivery

- **Current state:** `lib/services/otp_service.dart` supports **TextBee** (free SMS via your own spare Android SIM: 50/day, 300/month), **paid HTTP SMS gateways** (MSG91 / Twilio / Fast2SMS), or **Dev mode** (shows code on screen).
- **Test APK:** currently builds without SMS keys, so it runs in **Dev mode**.
- **WhatsApp note:** Official Meta WhatsApp Business API authentication (OTP) messages carry a small per-message fee in India — they are not completely free. TextBee remains the lowest-cost (\$0 software) launch option.
