# Quickstart — Implement & Verify 003

## Prerequisites

- Flutter SDK matching `pubspec.yaml` (`sdk: ^3.10.8`).
- Firebase CLI (`firebase login`, project `qr-mall` selected).
- Access to Firebase Console for **Authentication** and **Firestore**.

## 1. Firebase Console

1. **Authentication** → Sign-in method → enable **Email/Password** (not “Email link”).
2. Do **not** rely on password reset flows in-app (out of scope); optional: leave reset disabled for support simplicity.
3. **Firestore** → confirm database exists; after deploying new rules, test with two test accounts.

## 2. Local Flutter

```bash
cd /Users/mac/qr_mall
flutter pub get
# After adding firebase_auth:
flutter pub get
flutter run
```

## 3. Deploy rules & hosting (after implementation)

Smart QR **normalizes** the base URL so `https://your-host/` becomes `https://your-host/store_redirect.html?ios=…&android=…` (avoiding the Flutter shell at `/`). Default base in the app is `https://mall-qr.web.app/`; the encoded QR must hit [web/store_redirect.html](../../web/store_redirect.html) on the **same Firebase project** as [firebase_options.dart](../../lib/firebase_options.dart) (`projectId`: `qr-mall`) so scan counters sync to Firestore.

```bash
firebase deploy --only firestore:rules
flutter build web
firebase deploy --only hosting
```

Verify:

- Register user A / user B → each sees only own links (`users/{uid}/qr_records/...`).
- Open smart link on iOS/Android/desktop → correct store URL, no marketing shell (see `web/store_redirect.html` behavior).

## 4. Branch

Work on feature branch `003-firebase-phone-user-data` per [spec.md](./spec.md).
