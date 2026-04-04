# Quickstart: QR Mall (Flutter + Firebase)

## Prerequisites

- Flutter SDK (stable), Xcode (iOS), Android SDK
- Firebase project with **Firestore** enabled
- Node/npm optional (for `firebase-tools`, `flutterfire_cli`)

## 1. Clone / open repo

```bash
cd /Users/mac/qr_mall
```

## 2. Install dependencies

```bash
flutter pub get
```

## 3. Firebase configuration

1. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`
2. From project root: `flutterfire configure`
   - Select iOS + Android targets
   - This generates `lib/firebase_options.dart`

3. Firestore rules (demo only — **not for production**):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /qr_records/{id} {
      allow read, write: if true;
    }
  }
}
```

4. Deploy rules: `firebase deploy --only firestore:rules` (requires `firebase login` and `firebase init` if not done)

## 4. Store URLs

Edit `lib/services/device_service.dart` (or config) with real **App Store** and **Play Store** IDs/URLs for SC-004.

## 5. Run

```bash
flutter run
```

## 6. Verify acceptance

- Create a record online → appears with QR and **synced** state
- Airplane mode → create → **pending** → back online → **synced**
- Dashboard total and last activity match Firestore data
