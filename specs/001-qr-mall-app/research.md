# Phase 0 Research: QR Mall

## 1. Client stack

**Decision**: Flutter 3.x (Dart 3), targeting **iOS** and **Android**.

**Rationale**: Spec assumes a single mobile codebase; Firebase has first-class Flutter plugins.

**Alternatives considered**: Native Swift/Kotlin (higher cost for two stores); React Native (acceptable but team context is Dart/Flutter from spec structure).

## 2. Firebase integration

**Decision**: `firebase_core` + `cloud_firestore`; enable Firestore **persistence** on mobile to leverage built-in offline write queue.

**Rationale**: Matches FR-010a (offline queue + retry) without a custom disk queue initially; `SnapshotMetadata.hasPendingWrites` exposes pending state per document where supported.

**Alternatives considered**: Custom SQLite queue (more code, full control); Drift/Hive only (duplicates Firestore truth).

## 3. QR rendering

**Decision**: `qr_flutter` (or equivalent) to render `QrImageView` from payload string.

**Rationale**: Stable, widely used; encodes UTF-8 payloads per edge-case requirements.

**Alternatives considered**: `barcode` package; platform channels to native generators (unnecessary complexity).

## 4. Theming and localization

**Decision**: `ThemeData` dark theme in `theme/app_theme.dart`; `MaterialApp` with `localizationsDelegates` / `supportedLocales` and ARB files for **en** + **ar** (RTL).

**Rationale**: FR-009a (OS locale + RTL for Arabic).

## 5. Store and device

**Decision**: `dart:io` `Platform.isAndroid` / `isIOS` + `url_launcher` for store URLs; constants in `device_service.dart` (placeholders until store IDs exist).

**Rationale**: FR-009; SC-004 requires valid production URLs—documented in quickstart.

## 6. Open Firestore security model

**Decision**: Single collection `qr_records` with demo-friendly rules (read/write true) for development only; documented as **not production-safe**.

**Rationale**: Aligns with clarification Session 2026-04-04 (open demo).

**Alternatives considered**: Anonymous Auth + `request.auth.uid` (recommended for production; deferred).

## 7. Dashboard metrics

**Decision**: Total count via `QuerySnapshot.docs.length` or `count()` aggregation if available; last activity = max `createdAt` in queried set (or server-side ordering query limit 1).

**Rationale**: FR-005; immutable records so `createdAt` only.

## 8. Testing

**Decision**: `flutter_test` for unit/widget tests of validation (payload length); integration tests optional for later tasks.

**Rationale**: Constitution template references tests; minimal gate for MVP.
