# Contract: Firestore access from the Flutter app (003)

## Auth requirement

All reads/writes to user link data **MUST** occur only when `FirebaseAuth.instance.currentUser != null`.

## Paths

| Operation | Path pattern | Rule (intent) |
|-----------|--------------|----------------|
| List / watch QR records | `users/{uid}/qr_records` | `uid` **must** equal `currentUser.uid`. |
| Create | `users/{uid}/qr_records/{docId}` | Same; server timestamps on create. |
| Update / delete | same document | Same. |

## Error handling

- On `permission-denied`, show generic error (**FR-007**); do not leak other users’ data.
- On `unauthenticated`, route user to sign-in screen.

## Client API surface (Dart)

Implementations **SHOULD** centralize access in [`FirestoreService`](../../lib/services/firestore_service.dart) (or renamed repository) so UI screens do not construct raw paths with a mismatched `uid`.
