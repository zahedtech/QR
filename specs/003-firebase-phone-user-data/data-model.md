
# Data Model — 003 Firebase Per-User Data

## Entity: UserAccount (Firebase Auth)

| Field | Source | Notes |
|-------|--------|--------|
| `uid` | Firebase Auth | Primary key for Firestore paths. |
| `email` | Firebase Auth | Unique; normalization per Firebase defaults. |

No duplicate Firestore `users/{uid}` profile document required for MVP unless the app needs display name; optional `users/{uid}/profile` can be added later.

## Entity: UserLinkRecord (Firestore)

Maps to today’s [`QrRecord`](../../lib/models/qr_record.dart) fields; stored under **`users/{uid}/qr_records/{docId}`**.

| Field | Type | Required | Notes |
|-------|------|----------|--------|
| `title` | string | No | Max length aligned with current UI. |
| `payload` | string | Yes | Smart link HTTPS URL or encoded payload; keep `maxPayloadLength` (2048). |
| `createdAt` | timestamp | Server | `FieldValue.serverTimestamp()`. |
| `updatedAt` | timestamp | Server | Updated on write. |

**Indexes**: `createdAt` descending for list queries (same as current `orderBy`).

## Optional: scan / open telemetry

| Collection | Purpose | Notes |
|------------|---------|--------|
| `scan_stats/global` | **Legacy** global counters | Remove client writes from redirect page when rules tighten, or replace with secured design. |
| Future: `users/{uid}/link_stats/{linkId}` | Per-link opens | Out of scope unless product confirms; aligns with spec optional telemetry. |

## Firestore rules (intent)

- `users/{userId}/qr_records/{id}`: **read, write** iff `request.auth != null && request.auth.uid == userId`.
- Deny all other access by default.
- `scan_stats`: **no public write** after hardening; read restricted to authenticated owners or removed from client redirect.
