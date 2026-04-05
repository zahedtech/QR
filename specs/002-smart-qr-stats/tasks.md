# Tasks: 002-smart-qr-stats

## Phase 1 — Docs & prerequisites

- [x] Add `plan.md` (this feature)
- [x] Wire `check-prerequisites.sh` with `tasks.md` present

## Phase 2 — Core implementation

- [x] Add `smart_store_url_builder.dart` (HTTPS validation, compose smart URL, 2048 cap)
- [x] Add `scan_stats_service.dart` (Firestore `scan_stats/global` stream)
- [x] Add `smart_qr_screen.dart` (UI: inputs, flow, QR, stats, download/share)
- [x] Localize new strings (en/ar)
- [x] Add `public/store_redirect.html` + Firestore increment + redirect
- [x] Update `main.dart` navigation (Smart QR tab + existing tabs)
- [x] Add dependencies and platform permissions for gallery save

## Phase 3 — Validation

- [x] `flutter analyze` clean
- [x] Mark tasks complete in this file
