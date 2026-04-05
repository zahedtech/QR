# Plan Outline (003): Firebase, Phone + Password, Isolation, Muted UI, Direct Store

**Spec**: [spec.md](./spec.md)  
**Purpose**: High-level phases for `/speckit.plan` / engineering breakdown (not a substitute for detailed technical design).

## Phase A — Identity model

- Confirm **phone verification** flow (SMS) for registration and how **password** is stored and validated (Firebase capabilities vs. custom backend requirement).
- Map each **UserAccount** to **Firestore** security rules by **uid** (or equivalent) so data is strictly per-user.

## Phase B — Data & links

- Model **UserLinkRecord** collections and indexes; CRUD only through authenticated context.
- Ensure **link management** reads/writes go only to the signed-in user’s namespace.

## Phase C — End-user smart link (no visible web app)

- Implement **immediate redirect** to App Store / Play (HTTP 3xx, no HTML shell) or alternative architecture that still satisfies **FR-006** / **SC-004**.
- Align hosted redirect with **authentication** changes if the redirect endpoint must be user-specific.

## Phase D — Visual design

- Define **muted** palette tokens (primary/secondary buttons, surfaces) and accessibility checks (contrast).
- Apply consistently to buttons called out in the spec.

## Phase E — QA

- Isolation tests (two users), sign-in failure cases, smart-link open tests on iOS/Android reference devices.

**Next command**: `/speckit.plan` for full technical context, dependencies, and file-level tasks; then `/speckit.tasks`.
