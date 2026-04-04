# Contracts: Firestore (conceptual)

REST is not the primary API; the app uses the **Firestore SDK**. This document defines operations and payloads for testing and codegen alignment.

## Collection: `qr_records`

### Create (merge false)

- **Operation**: `doc(id).set(data)` or `add(data)` with predetermined `id`
- **Payload**:
  - `title`: string | null
  - `payload`: string
  - `createdAt`: server timestamp
  - `updatedAt`: server timestamp (same as create)

### Read list

- **Operation**: `collection('qr_records').orderBy('createdAt', descending: true).snapshots()`
- **Returns**: ordered documents for home list

### Read aggregate for dashboard

- **Operation**: same query or `count()` aggregation + single doc query `orderBy(createdAt desc).limit(1)` for “last activity”

### Update / Delete

- **Not in scope** for this release

## Error contract

| Condition              | User-visible behavior |
|------------------------|------------------------|
| Permission denied      | Message + no crash     |
| Network / unavailable  | Offline queue / retry  |
| Validation failure     | Inline field error     |
