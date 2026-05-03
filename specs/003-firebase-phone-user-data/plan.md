# Implementation Plan: Firebase Per-User Data, Email + Password, Muted UI, Direct Store Opens

**Branch**: `003-firebase-phone-user-data` | **Date**: 2026-04-05 | **Spec**: [spec.md](./spec.md)  
**Input**: Feature specification from `/specs/003-firebase-phone-user-data/spec.md`

**Related artifacts**: [research.md](./research.md) · [data-model.md](./data-model.md) · [quickstart.md](./quickstart.md) · [contracts/firestore-access.md](./contracts/firestore-access.md)

## Summary

Deliver **per-user isolation** for QR/link records on Firebase using **Email/Password** auth (no SMS OTP; **no in-app password reset** this release), **harden Firestore rules** (replacing today’s open `qr_records` rules), align **smart-link** hosting with **FR-006** / **SC-004** / **SC-005** (minimal or no visible landing text; direct store redirects including desktop), and apply a **muted** theme (especially buttons) via shared tokens in [`lib/theme/app_theme.dart`](../../lib/theme/app_theme.dart) while reducing vivid local colors in [`lib/screens/home_screen.dart`](../../lib/screens/home_screen.dart).

## Technical Context

| Item | Value |
|------|--------|
| **Language/Version** | Dart 3.x / Flutter (SDK `^3.10.8` per [`pubspec.yaml`](../../pubspec.yaml)) |
| **Primary dependencies** | `firebase_core`, `cloud_firestore`; **add** `firebase_auth` |
| **Storage** | Cloud Firestore (`users/{uid}/qr_records/...` — see [data-model.md](./data-model.md)) |
| **Testing** | `flutter_test`; manual iOS/Android/desktop checks for auth isolation and redirects |
| **Target platform** | Android, iOS, Web (Firebase Hosting for redirect page), macOS/Windows as secondary |
| **Project type** | Single Flutter repo + Firebase backend |
| **Performance goals** | Responsive CRUD on link list; redirect page executes in one tick after optional UA detection |
| **Constraints** | No password reset UX; no SMS; public redirect must not undermine locked-down rules |
| **Scale/scope** | Single app, modest document count per user; global scan stats legacy path to be secured or simplified |

## Constitution Check

Project [`.specify/memory/constitution.md`](../../.specify/memory/constitution.md) is still a **template** (not ratified). **Gate**: No additional constitution gates; follow spec FR/SC and security baselines in [research.md](./research.md).

## Project Structure

### Documentation (this feature)

```text
specs/003-firebase-phone-user-data/
├── plan.md                 # This file
├── research.md             # Phase 0 decisions
├── data-model.md           # Entities & paths
├── quickstart.md           # Console + CLI verification
├── contracts/
│   └── firestore-access.md # Client/server rule intent
└── tasks.md                # Produced by /speckit.tasks (not this command)
```

### Source code (repository root)

```text
lib/
├── main.dart                 # Auth gate + app shell
├── firebase_options.dart     # Generated
├── models/
│   └── qr_record.dart
├── screens/
│   ├── dashboard_screen.dart
│   ├── home_screen.dart
│   └── smart_qr_screen.dart
├── services/
│   ├── firestore_service.dart   # Move queries to users/{uid}/qr_records
│   ├── scan_stats_service.dart  # Revisit after rules tighten
│   └── smart_store_url_builder.dart
├── theme/
│   └── app_theme.dart
web/
├── index.html
└── store_redirect.html       # Minimize visible copy; UA → store URLs
firebase.json                 # Hosting; ensure static redirect asset not swallowed
firestore.rules
```

**Structure decision**: Stay in a **single Flutter package**; no new packages unless tests require shared fakes.

## Architecture (high level)

```mermaid
flowchart LR
  subgraph client [Flutter app]
    UI[Screens]
    Auth[firebase_auth]
    FS[FirestoreService]
    UI --> Auth
    UI --> FS
  end
  Auth --> FirebaseAuth
  FS --> Firestore[(Firestore users uid qr_records)]
  subgraph hosting [Firebase Hosting]
    Redir[store_redirect.html]
  end
  Browser --> Redir
  Redir --> Stores[App Store / Play]
```

## Implementation phases

### Phase 1 — Dependencies & Firebase Auth

1. Add `firebase_auth` to [`pubspec.yaml`](../../pubspec.yaml); run `flutter pub get`.
2. Enable Email/Password in Firebase Console ([quickstart](./quickstart.md)).
3. Implement **auth orchestration** in [`lib/main.dart`](../../lib/main.dart) (or small `lib/app.dart`): `StreamBuilder<User?>` / `Listenable` for `authStateChanges()`, show **login/register** UI when null, existing `IndexedStack` shell when signed in.
4. Add screens/widgets for **email + password** register and sign-in (validation: non-empty password, email format, Firebase error messages mapped safely — **FR-007**).

### Phase 2 — Firestore per-user paths & rules

1. Update [`FirestoreService`](../../lib/services/firestore_service.dart) to use `users/{uid}/qr_records` with `uid` from `FirebaseAuth.instance.currentUser` (throw / assert if null).
2. Update [`QrRecord`](../../lib/models/qr_record.dart) / callers if field names change; keep `fromDoc` factory.
3. Replace [`firestore.rules`](../../firestore.rules): match `users/{userId}/qr_records/{id}` with `request.auth.uid == userId`; **deny** legacy open `qr_records` or migrate data explicitly (document migration in PR).
4. Revise **`scan_stats`**: remove insecure client writes from [`web/store_redirect.html`](../../web/store_redirect.html) **or** restrict rules + documented alternative (see [research.md](./research.md)); update [`ScanStatsService`](../../lib/services/scan_stats_service.dart) if paths change.

### Phase 3 — Smart link & hosting

1. Ensure smart QR **base URL** (in app) resolves to hosted `store_redirect.html` with `ios` & `android` query params (existing [`SmartStoreUrlBuilder`](../../lib/services/smart_store_url_builder.dart)).
2. **Minimize** visible HTML: empty body or instant script-only redirect; remove or hide “Redirecting…” copy to satisfy **SC-004** / **SC-005**.
3. **Desktop UA**: implement deterministic choice (document default — e.g. Play for generic desktop) per [research.md](./research.md).
4. Confirm [`firebase.json`](../../firebase.json) Hosting: static files in `build/web` include `store_redirect.html`; adjust rewrites only if catch-all blocks (typically static wins).

### Phase 4 — Muted UI

1. Extend [`AppTheme.dark()`](../../lib/theme/app_theme.dart): subdued `ColorScheme` (lower saturation seed or explicit `primary` / `secondary`); `filledButtonTheme`, `elevatedButtonTheme`, `navigationBarTheme` for non-vivid buttons (**FR-005**, **SC-003**).
2. Refactor [`HomeScreen`](../../lib/screens/home_screen.dart) constants (`_primary`, `_tertiary`, etc.) to use theme colors; repeat spot-check on [`dashboard_screen.dart`](../../lib/screens/dashboard_screen.dart) and [`smart_qr_screen.dart`](../../lib/screens/smart_qr_screen.dart).

### Phase 5 — QA

1. Two accounts: isolation **SC-001** on Firestore paths.
2. Sign-in failure paths: wrong password, unknown email — safe messages.
3. Smart link: physical/simulator iOS & Android + desktop browser — **SC-004** / **SC-005**.
4. Optional: widget tests for auth-gated `FirestoreService` with mocked `FirebaseAuth` (timeboxed).

## Complexity Tracking

| Violation | Why needed | Simpler alternative rejected because |
|-----------|------------|-------------------------------------|
| None planned | — | — |

## Risks & mitigations

| Risk | Mitigation |
|------|------------|
| Existing data in flat `qr_records` | One-time migration script or manual export; communicate dev-only wipe if acceptable. |
| Redirect page relied on open Firestore rules | Remove client Firestore from HTML or use secured server path before production. |
| Vivid colors scattered | Centralize in `AppTheme`; grep for `0xFF00` patterns in `lib/`. |

**Next command**: `/speckit.tasks` to break the above into actionable checklist items in `tasks.md`.
