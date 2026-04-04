# Data Model: QR Mall

## Entity: QrRecord

| Field        | Type        | Rules |
|-------------|-------------|--------|
| `id`        | string      | Document ID; prefer **client-generated** UUID v4 to avoid collisions on offline creates (see spec edge case on duplicate ids). |
| `title`     | string?     | Optional; max practical length ~256 UI chars (not enforced in Firestore if absent). |
| `payload`   | string      | Required; **1–2048** chars inclusive; trim whitespace; reject empty after trim. |
| `createdAt` | timestamp   | `FieldValue.serverTimestamp()` on write; used for ordering and dashboard “last activity”. |
| `updatedAt` | timestamp?  | Optional; mirror `createdAt` on create for this release (no user updates). |

## Firestore mapping

- **Collection**: `qr_records`
- **Document ID**: `id` (UUID string)

## Sync status (UI layer)

Not necessarily stored as a field if using Firestore pending metadata:

| UI value   | Source |
|-----------|--------|
| `pending` | Local doc has `hasPendingWrites == true` OR optimistic row before server ack |
| `synced`  | Server ack, no pending writes |
| `failed`  | Write error after retries (surface from catch / stream error) |

If metadata is insufficient on a platform, add optional field `syncState` in Firestore **only for debugging**—prefer SDK signals first.

## Validation (client)

- `payload`: required, `length <= 2048` after trim, `isNotEmpty`
- Reject before `set`/`add` to queue

## Relationships

- None (flat list of documents; open collection, no user partition).

## State transitions

- **Create**: User submits → validate → write (offline OK) → UI shows pending → synced on ack.
- **No edit/delete** in scope.
