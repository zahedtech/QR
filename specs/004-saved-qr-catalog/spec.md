# Feature Specification: Saved QR Catalog, Editable Links, Reliable Scan Statistics

**Feature Branch**: `004-saved-qr-catalog`  
**Created**: 2026-04-06  
**Status**: Draft  
**Input**: User description: Persist QR creations from Home and Smart QR; a page listing created QRs with links; ability to edit links after creation; data stored in the project cloud; scan statistics must increase correctly when links are scanned (verified behavior).

## Clarifications (recorded 2026-04-06)

| Topic | Decision |
|--------|----------|
| **Scan statistics scope** | **Both**: a **global** summary the owner can see, **and** **per saved Smart QR / campaign** counts so each catalog entry can show its own scan activity (in addition to any dashboard totals). |
| **Locale / other specs** | Cross-feature copy rules remain in **[005-locale-ar-default](../005-locale-ar-default/spec.md)**. |

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Save every QR the user creates (Priority: P1)

Whether the user creates a QR from the **Home** flow or the **Smart QR** flow, the result is **persisted** for that signed-in user and remains available after closing the app or switching devices (when signed in again).

**Why this priority**: Without durable saves, the catalog and editing goals have nothing to attach to.

**Independent Test**: Create items from both entry points; sign out and sign in (or reinstall on a second device); confirm nothing is lost for that account.

**Acceptance Scenarios**:

1. **Given** a signed-in user, **When** they save a QR from the Home experience, **Then** it appears among their saved items in the product.
2. **Given** a signed-in user, **When** they save a Smart QR (store links / redirect), **Then** it appears among their saved items.
3. **Given** a returning session, **When** the user opens the catalog, **Then** previously saved items load for **that user only**.

---

### User Story 2 - Catalog page for created QRs and links (Priority: P1)

The user has a **dedicated place** in the app that lists **all QR items they created**, with enough information to see **what each QR represents** (labels where applicable) and the **relevant links or encoded content** (e.g. store URLs, redirect base, or payload—according to the type of QR).

**Why this priority**: Central visibility is the core of “what did I create?” and supports trust and reuse.

**Independent Test**: With several saved items of mixed types, open the catalog; confirm list completeness, readable labels/links, and no other user’s items.

**Acceptance Scenarios**:

1. **Given** saved items exist, **When** the user opens the catalog, **Then** they see a list of their creations with associated link or content fields.
2. **Given** two different accounts, **When** both open the catalog, **Then** each sees **only their own** saved items.

---

### User Story 3 - Edit links and content after creation (Priority: P1)

After an item is saved, the user can **change** the stored URLs or main content (within product limits) so future sharing or regenerated codes reflect the update **without** having to recreate everything from scratch if the product allows regeneration.

**Why this priority**: Business links and store URLs change; editing is a recurring need.

**Independent Test**: Open an existing saved item, change a link, save; confirm the stored values update and any regenerated QR matches the new data (if the product provides regeneration).

**Acceptance Scenarios**:

1. **Given** a saved Smart QR entry, **When** the user edits Apple App Store, Google Play, or redirect base fields and saves, **Then** the stored values update and the user receives clear success or failure feedback.
2. **Given** a saved Home-style entry with editable text fields, **When** the user edits and saves, **Then** updates persist for that user.
3. **Given** invalid input (e.g. empty required field, malformed URL per product rules), **When** the user tries to save, **Then** the system blocks save with a clear message.

---

### User Story 4 - Scan statistics increase correctly (Priority: P1)

When an end user **opens the published smart link** (scan or tap) in a realistic mobile browser, **scan-related statistics** that the product exposes to the owner **increase in a verifiable way** (e.g. total and platform-relevant counts), consistent with the device type, without requiring the end user to sign in.

**Why this priority**: The stakeholder reported that counts did not increase; this is a correctness requirement for the campaign workflow.

**Independent Test**: Note baseline counts; open the smart link from a test iOS and Android device (or equivalent); refresh or wait for the UI to update; confirm increments match expectations.

**Acceptance Scenarios**:

1. **Given** a valid published smart link and visible baseline statistics, **When** the link is opened on a representative **iPhone/iPad** browser, **Then** the relevant counters increase appropriately.
2. **Given** the same link, **When** opened on a representative **Android** browser, **Then** the relevant counters increase appropriately.
3. **Given** a failed or blocked write (e.g. offline, policy), **When** the user views statistics, **Then** they see a safe state (no crash; optional message if the product defines one).
4. **Given** a saved Smart QR with its own statistics, **When** that link is opened, **Then** the **per-campaign** counters for that entry increase in line with global rules, in a verifiable way.

---

### Edge Cases

- Offline: edits may queue or be blocked with clear status; no silent merge across users.
- Very long URLs or payloads: validation and limits remain consistent with the rest of the product.
- User deletes or archives an entry (if out of scope, document as not in this release).
- Multiple rapid scans: counts should remain consistent with product rules (no negative numbers; monotonic totals where applicable).
- Same smart link opened many times: behavior matches documented counting rules (e.g. one increment per open session vs per day—**default**: each successful open increments unless a future policy says otherwise).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST **persist** user-created QR entries from **both** the Home and Smart QR flows to the **agreed cloud backend**, scoped to the signed-in user.
- **FR-002**: The system MUST provide a **catalog view** listing the signed-in user’s saved QR entries with their **links or encoded content** visible in a readable form.
- **FR-003**: The system MUST allow the signed-in user to **update** stored fields (links and/or content) for their own entries after creation, subject to validation rules.
- **FR-004**: The system MUST **isolate** data so one user cannot read, modify, or delete another user’s saved catalog entries.
- **FR-005**: For **smart store links**, the system MUST ensure that **scan statistics** exposed in the product **reflect** successful opens in a way that is **testable** on reference iOS and Android browsers (increments occur when conditions are met).
- **FR-006**: The system MUST expose **both** **aggregate** scan metrics (product- or owner-level summary) **and** **per saved Smart QR / campaign** metrics where a distinct published link exists, consistent with **Clarifications**.
- **FR-007**: The system MUST fail safely on save or load errors and MUST NOT expose other users’ data in any error path.

### Key Entities *(include if feature involves data)*

- **SavedQrEntry**: A user-owned record representing one created QR campaign (from Home or Smart QR), with optional title/label, fields for payload or store/redirect links depending on type, and timestamps as needed for sorting.
- **ScanStatisticsView** (presentation): Aggregate totals and platform splits **plus** per-saved-campaign figures where applicable; must stay consistent with opens of published smart links.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: In testing, **100%** of items created from **Home** and **Smart QR** appear in the catalog for the same account after a normal sync and sign-in cycle.
- **SC-002**: **95%** of test users complete an **edit-and-save** path within **3 minutes** when following on-screen guidance.
- **SC-003**: On **reference iOS and Android** devices, **100%** of controlled “open smart link” trials show a **non-decreasing** scan total that matches the expected increment rule for that trial (for **both** global and **per-campaign** views, where shown).
- **SC-004**: Cross-account checks: **100%** of attempts show **no** visibility of another user’s catalog entries.

## Assumptions

- Stakeholders continue to use the **same cloud backend family** as the rest of the product (per-user isolation already assumed).
- **Statistics** include **global** aggregates and **per saved Smart QR** counts (**Clarifications**); implementation shape is chosen in planning but outcomes are fixed here.
- Regeneration of the **QR image** after editing is **in scope** if the product already offers generation/export; otherwise editing still persists data even if the user must tap “generate again” explicitly.

## Related specifications

- **[005-locale-ar-default](../005-locale-ar-default/spec.md)**: لغة الواجهة تتبع لغة الجهاز، والافتراضي **العربية** عند عدم الدعم؛ يجب أن تُضاف نصوص **عربية** كاملة لأي شاشات جديدة بما فيها الكتالوج والتعديل.
