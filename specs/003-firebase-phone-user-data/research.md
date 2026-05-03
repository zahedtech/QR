# Phase 0 — Research & Decisions (003)

**Spec**: [spec.md](./spec.md)  
**Date**: 2026-04-05

## 1. Authentication

| Option | Notes |
|--------|--------|
| Firebase Auth **Email/Password** | Matches clarified spec (no SMS OTP). Password reset **out of scope** — do not enable or surface “forgot password” in app unless product changes. |
| Custom token / phone | Rejected: spec requires email + password only. |

**Dependency**: Add [`firebase_auth`](https://pub.dev/packages/firebase_auth) to the Flutter app; enable Email/Password provider in Firebase Console.

## 2. Firestore data layout & isolation

| Option | Pros | Cons |
|--------|------|------|
| **A. Subcollections** `users/{uid}/qr_records/{id}` | Natural isolation; rules are simple (`request.auth.uid == userId`). | Path changes from today’s flat `qr_records`. |
| **B. Flat** `qr_records/{id}` + `ownerUid` field | Easier migration from current code | Rules must validate `resource.data.ownerUid == request.auth.uid` on every read/write. |

**Decision**: **A (subcollections)** preferred for clearer rules and mental model; migration: one-time backfill or cutover (dev/staging) acceptable for this feature branch.

## 3. Global `scan_stats` vs per-user telemetry

Current: [`lib/services/scan_stats_service.dart`](../../lib/services/scan_stats_service.dart) reads `scan_stats/global`. Hosted [`web/store_redirect.html`](../../web/store_redirect.html) increments via client Firestore (demo rules `allow write: if true`).

**Decision for this feature**:

- Tighten **Firestore rules** so anonymous clients **cannot** write arbitrary data.
- **Redirect page**: Prefer **no Firestore writes from the browser** for MVP security; if scan counts remain, use **per-user** or **server-side** (Cloud Function / Callable) in a follow-up. Minimum for 003: **remove or gate** client writes from `store_redirect.html` when rules lock down, or use a **dedicated** collection with strict validation (documented in [data-model.md](./data-model.md)).

## 4. Smart link / hosting

- **Encoding**: Existing [`SmartStoreUrlBuilder`](../../lib/services/smart_store_url_builder.dart) uses HTTPS `base` + `ios` / `android` query params — keep; ensure hosted **base URL** points to `store_redirect.html` (or equivalent) on Firebase Hosting.
- **UX**: Replace visible `<p>Redirecting…</p>` with **empty/minimal body** + immediate `location.replace` to satisfy **FR-006** / **SC-004** / **SC-005**.
- **Desktop**: Clarified — direct to store URLs, no text-heavy landing. Implement **User-Agent** branch: iOS → `ios` URL; Android → `android` URL; **desktop** → single direct redirect (e.g. **Play** or **App Store** per product choice — document default in implementation, e.g. Play for generic desktop UA).

## 5. UI (muted)

- Replace **vivid** local colors in [`home_screen.dart`](../../lib/screens/home_screen.dart) (e.g. `0xFF00F4FE`, `0xFFCAFD00`) with **subdued** tokens from [`theme/app_theme.dart`](../../lib/theme/app_theme.dart) (extend `AppTheme` with `ColorScheme` / component themes for primary buttons).

## 6. Testing

- **flutter_test** + manual device checks per SC-001–SC-005; optional `firebase_auth` mocks for unit tests of services (no strict TDD requirement — constitution template not ratified).
