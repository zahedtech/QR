# Tasks: Firebase Per-User Data (003)

**Input**: [plan.md](./plan.md), [spec.md](./spec.md)

## Phase 1: Setup — Dependencies and auth UI

- [x] T001 Add `firebase_auth` in [pubspec.yaml](../../pubspec.yaml); `flutter pub get`
- [x] T002 [US1] Add [lib/screens/auth_screen.dart](../../lib/screens/auth_screen.dart) (email + password register/sign-in; mapped Firebase errors)
- [x] T003 [US1] Wire auth gate in [lib/main.dart](../../lib/main.dart): `StreamBuilder` on `authStateChanges()`, `AuthScreen` vs `QrMallShell`
- [x] T004 [US1] Add sign-out actions on [home_screen.dart](../../lib/screens/home_screen.dart), [dashboard_screen.dart](../../lib/screens/dashboard_screen.dart), [smart_qr_screen.dart](../../lib/screens/smart_qr_screen.dart); l10n strings in ARB files

## Phase 2: Firestore per-user data and rules

- [x] T005 [US2] Update [lib/services/firestore_service.dart](../../lib/services/firestore_service.dart) to `users/{uid}/qr_records`
- [x] T006 [US2] Harden [firestore.rules](../../firestore.rules): user subtree, deny legacy `qr_records`, lock `scan_stats` writes
- [x] T007 [US2] Remove client Firestore from [web/store_redirect.html](../../web/store_redirect.html) (stats no longer incremented from browser)

## Phase 3: Smart link and hosting

- [x] T008 [US4] Minimal redirect-only [web/store_redirect.html](../../web/store_redirect.html); iOS/Android/Mac/desktop UA branches
- [x] T009 [US4] Confirm [SmartStoreUrlBuilder](../../lib/services/smart_store_url_builder.dart) + default base URL in Smart QR screen

## Phase 4: Muted UI

- [x] T010 [US3] Muted tokens in [lib/theme/app_theme.dart](../../lib/theme/app_theme.dart)
- [x] T011 [US3] Refactor [home_screen.dart](../../lib/screens/home_screen.dart), [dashboard_screen.dart](../../lib/screens/dashboard_screen.dart), [smart_qr_screen.dart](../../lib/screens/smart_qr_screen.dart) to use theme / AppTheme

## Phase 5: QA and validation

- [x] T012 Run `dart analyze lib` and `flutter test`; release web build includes `store_redirect.html`
- [x] T013 Document manual steps: enable Email/Password in Console; `firebase deploy --only firestore:rules` per [quickstart.md](./quickstart.md)

## Dependencies

Phases 1–2 block data access; Phase 3–4 can follow Phase 2; Phase 5 last.
