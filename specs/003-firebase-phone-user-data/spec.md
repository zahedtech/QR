# Feature Specification: Firebase Per-User Data, Phone + Password, Muted UI, Direct Store Opens

**Feature Branch**: `003-firebase-phone-user-data`  
**Created**: 2026-04-05  
**Status**: Draft  
**Input**: User description: Per-user Firebase storage and link management; phone number + password authentication; isolated data per user; subdued non-vivid UI (especially buttons); opening smart links must send users straight to the App Store or Google Play without opening a visible web project page.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Register and sign in with phone + password (Priority: P1)

A new user registers with their **mobile number** and a **password**. A returning user signs in with the same credentials. After authentication, only **that user’s** data is available in the app.

**Why this priority**: Without secure identity and isolation, per-user link management cannot be trusted.

**Independent Test**: Register two distinct accounts; confirm each sees only their own links and settings.

**Acceptance Scenarios**:

1. **Given** a valid unused mobile number and a password meeting policy, **When** the user completes registration, **Then** an account exists and the user is signed in.
2. **Given** an existing account, **When** the user signs in with correct phone + password, **Then** they reach the authenticated experience.
3. **Given** wrong password or unknown number, **When** the user attempts sign-in, **Then** access is denied with a clear, safe message (no credential leakage).

---

### User Story 2 - Manage links and data in the cloud, per user (Priority: P1)

A signed-in user creates, views, and manages **their** store links (and related smart-link data) stored in the **project cloud backend**. No other user can read or change another user’s records.

**Why this priority**: Core product value is personalized, persistent link management.

**Independent Test**: Create links as User A; sign in as User B; confirm User B does not see User A’s items.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they save link data, **Then** it is stored and reappears after restart or new device sign-in for **that user only**.
2. **Given** two users, **When** both use the app, **Then** data remains **isolated** by identity (no cross-user visibility or edit).

---

### User Story 3 - Subdued visual design (Priority: P2)

The interface uses a **muted, non-vivid** look: backgrounds and **buttons** avoid loud saturation; emphasis comes from hierarchy and contrast, not neon or harsh primaries.

**Why this priority**: Matches brand comfort and readability; secondary to security and data flows.

**Independent Test**: Design review checklist confirms primary buttons are “muted” relative to a vivid baseline (see Success Criteria).

---

### User Story 4 - End-user opens smart link → direct store destination (Priority: P1)

When someone scans or opens the **smart store link**, they are taken **directly** to the correct **App Store** or **Google Play** listing **without** an intermediate **visible web experience** of this product (no full-screen web app page, no marketing shell that the user must dismiss). A **brief technical redirect** (e.g. immediate HTTP redirect with no meaningful page content) is acceptable if required to choose the correct store.

**Why this priority**: Matches campaign expectation: straight to install, not a detour through a web UI.

**Independent Test**: Open the same encoded link on iOS and Android test devices; observe navigation to the correct store without interacting with a web page of this project.

**Acceptance Scenarios**:

1. **Given** a valid smart link produced by the product, **When** opened on a typical iPhone browser, **Then** the user reaches the **Apple** destination **without** viewing a product web page (redirect-only path is OK).
2. **Given** the same link opened on a typical Android device, **When** the browser resolves the link, **Then** the user reaches the **Google Play** destination under the same “no visible web app page” rule.
3. **Given** desktop or unknown environments, **When** the link is opened, **Then** behavior is defined (e.g., sensible fallback or minimal message) without breaking mobile success paths.

---

### Edge Cases

- Lost password / reset flows (scope: document whether in or out of this release).
- Duplicate registration for the same phone number: blocked with clear messaging.
- Weak passwords: rejected with policy hints.
- Offline use: read-only or queued actions with clear status; no silent cross-user merge.
- International phone formats: validation and normalization rules documented for testing.
- Abuse: rate limits on sign-in attempts (high-level expectation; detail in planning).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST authenticate users with **mobile number** + **password** for both registration and routine sign-in, per stakeholder assumption on verification (see Assumptions).
- **FR-002**: The system MUST persist user-owned link and configuration data in the **agreed cloud backend** so it is available across sessions and devices for the same account.
- **FR-003**: The system MUST **isolate** data so one user cannot read, modify, or delete another user’s stored links or related records.
- **FR-004**: Signed-in users MUST be able to **create, list, update, and delete** (where product allows) their own link records through the app.
- **FR-005**: The default signed-in experience MUST use a **muted** color system: **no vivid / neon** primary surfaces; **buttons** MUST use **subdued** tones (lower saturation) while remaining accessible (contrast for text and icons).
- **FR-006**: Smart store resolution MUST send mobile visitors **directly** to the appropriate **store listing** without presenting a **visible web application page** of this product; immediate redirects without readable landing content are permitted to satisfy platform constraints.
- **FR-007**: The system MUST fail safely on backend or network errors and MUST NOT expose other users’ data in any error path.

### Key Entities *(include if feature involves data)*

- **UserAccount**: Identified by verified or registered mobile identifier; authenticates with password per policy.
- **UserLinkRecord** (or equivalent): Store URLs and smart-link metadata belonging to exactly one **UserAccount**.
- **ScanOrOpenTelemetry** (optional): If statistics remain, they MUST be attributable per user or campaign per privacy rules (detail in planning).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In testing, **100%** of cross-user isolation checks pass (User A cannot see User B’s items).
- **SC-002**: **95%** of test users complete **first successful sign-in** within **5 minutes** when following on-screen guidance.
- **SC-003**: Heuristic or design review: **100%** of primary buttons meet the **muted** style definition (documented rubric: e.g., saturation below agreed threshold vs. reference vivid palette).
- **SC-004**: On **iOS** and **Android** reference devices, **100%** of smart-link trials reach the correct store **without** a visible intermediate product web page (redirect-only allowed).

## Assumptions

- Stakeholders target **Firebase** (authentication + database) as the implementation family for cloud persistence and security rules; specifications remain **outcome-focused**; concrete services are chosen in planning.
- **Phone ownership** for new accounts uses industry-standard **SMS verification** during first registration unless a later decision removes it; ongoing login remains **phone + password** as requested.
- “**No web page**” allows **HTTP 3xx redirects** and blank/minimal responses that do not constitute a user-facing product screen.
