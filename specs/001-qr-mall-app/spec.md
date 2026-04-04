# Feature Specification: QR Mall (Flutter + Firebase)

**Feature Branch**: `001-qr-mall-app`  
**Created**: 2026-04-04  
**Status**: Draft  
**Input**: User description: "Flutter QR Mall: Firestore-backed QR records, home + dashboard, dark theme, animated QR frame"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create, persist, and display QR records (Priority: P1)

A user opens the app, enters a label and the text or URL to encode, saves the record, and sees a scannable QR code for that content. Records are stored remotely so they persist across sessions and devices that use the same backend.

**Why this priority**: Without persisted QR content and a visible code, the product delivers no core value.

**Independent Test**: Create a record with valid payload, relaunch the app (or refresh data), and confirm the same record appears with a correct QR encoding of the payload.

**Acceptance Scenarios**:

1. **Given** the user is on the home flow with connectivity, **When** they submit a new record with non-empty payload and optional title, **Then** the system persists it and displays a QR representing the payload.
2. **Given** at least one saved record exists, **When** the user opens the home flow, **Then** they see their records (or the selected record) with an accurate QR for the stored payload.
3. **Given** Firestore write fails (network or rules), **When** the user saves, **Then** the user sees a clear error and no silent data loss (local state must not claim success).

---

### User Story 2 - Statistics dashboard (Priority: P2)

A user opens a dashboard screen that summarizes activity: total number of QR records and when the most recent record was created or last updated (“last activity”).

**Why this priority**: Visibility into usage supports trust and quick sanity checks without opening each record.

**Independent Test**: With a known number of documents in the collection, open the dashboard and verify counts and last-activity time match expectations after creating or editing records.

**Acceptance Scenarios**:

1. **Given** N persisted records, **When** the user opens the dashboard, **Then** the total count shows N.
2. **Given** a new record was just created, **When** the user opens the dashboard, **Then** last activity reflects the latest `createdAt` or `updatedAt` among records.
3. **Given** no records exist, **When** the user opens the dashboard, **Then** the UI shows an empty state (zero count) without errors.

---

### User Story 3 - Dark theme, animated QR frame, and store/device context (Priority: P3)

The app presents a consistent dark visual theme. The QR is shown inside an animated border/frame for emphasis. The user can see which platform the app runs on and access an appropriate app-store listing link when relevant (e.g., to update or share the app).

**Why this priority**: Improves polish and distribution; it does not block MVP data flows covered in P1–P2.

**Independent Test**: On Android and iOS (or emulators), verify theme contrast, animation presence, platform label, and that the store URL opens the correct listing for that platform.

**Acceptance Scenarios**:

1. **Given** any primary screen, **When** rendered, **Then** default appearance follows the defined dark theme tokens (background, text, accents).
2. **Given** a QR is shown on the home flow, **When** the user views it, **Then** a visible animated frame/border surrounds the QR without obscuring scanability.
3. **Given** the user requests the store link, **When** they activate it, **Then** the OS opens the platform-appropriate store URL for this app.

---

### Edge Cases

- Empty or whitespace-only payload on save: validation prevents persistence and explains the issue.
- Extremely long payload strings: system either enforces a max length with messaging or handles encoding failures gracefully.
- Offline or flaky network: reads/writes surface retry-friendly errors; dashboard may show stale cached data only if product explicitly allows caching—otherwise show error/empty per policy.
- Firestore security rules deny access: user sees permission denied or generic failure per UX policy, not a crash.
- Clock skew: “last activity” uses server timestamps where possible to avoid misleading ordering.
- Special characters and international text in payload: QR must encode content as intended for scanners.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST let users create a **QrRecord** with a required **payload** (text or URL string) and an optional **title**.
- **FR-002**: System MUST persist each **QrRecord** in Cloud Firestore with stable identity and timestamps.
- **FR-003**: System MUST render a QR code bitmap or equivalent that encodes the stored **payload** for each viewed record.
- **FR-004**: System MUST list or navigate among saved records from the home experience so users can return to a previously saved code.
- **FR-005**: System MUST provide a dashboard showing **total record count** and **last activity** derived from record timestamps.
- **FR-006**: System MUST initialize Firebase before presenting UI that depends on backend data.
- **FR-007**: System MUST use a dark theme as the default visual mode for primary screens.
- **FR-008**: System MUST display the QR with a non-blocking animated border/frame around the code area.
- **FR-009**: System MUST detect platform (at minimum Android vs iOS) and expose a correct store listing URL for the app on that platform.
- **FR-010**: System MUST handle Firestore and network failures with user-visible feedback and without claiming success when persistence failed.

### Key Entities *(include if feature involves data)*

- **QrRecord**: A single saved QR item. Represents user-facing content to encode.
  - **id**: Unique document identifier.
  - **title**: Optional short label for lists and headers.
  - **payload**: Required string to encode (plain text or URL).
  - **createdAt**: When the record was first saved.
  - **updatedAt**: When the record was last modified (if updates are supported; otherwise may mirror `createdAt`).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A new user can create their first saved QR record and see it rendered within **3 minutes** on a supported device with working network and credentials.
- **SC-002**: After saving **5** distinct records, the dashboard reports **total count = 5** and **last activity** matching the newest timestamp within **one minute** of server time resolution.
- **SC-003**: In usability testing, **90%** of participants successfully complete “create + view QR + find record again after returning to the app” on first attempt without support.
- **SC-004**: On supported Android and iOS builds, **100%** of store-link activations open a valid marketplace URL for the app (no dead links in production configuration).
