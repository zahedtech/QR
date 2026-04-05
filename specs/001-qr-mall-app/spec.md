# Feature Specification: QR Mall (Flutter + Firebase)

**Feature Branch**: `001-qr-mall-app`  
**Created**: 2026-04-04  
**Status**: Draft  
**Input**: User description: "Flutter QR Mall: Firestore-backed QR records, home + dashboard, dark theme, animated QR frame"

## Clarifications

### Session 2026-04-04

- Q: How should QrRecord data be isolated in Firestore? → A: **Open demo** — a shared collection with **no user authentication**; all app instances may read/write the same pool of records (prototype/demo posture; privacy guarantees are not provided).
- Q: Can users edit or delete a QrRecord after creation? → A: **View only** — no in-app **edit** or **delete** after save; records are **immutable** from the user’s perspective for this release.
- Q: Behavior when offline? → A: **Queued writes with later sync** — new saves are **held locally** and **pushed** when connectivity returns; the UI MUST show **sync status** (pending / synced / failed).
- Q: UI language policy? → A: **Follow OS locale**; support **RTL** layout when the active locale is right-to-left (e.g. Arabic).
- Q: Maximum payload length? → A: **2048 characters** (inclusive); longer input is **blocked** with a clear validation message before save or queue.

### Session 2026-04-05

- Q: One “smart” QR for both App Store and Google Play, with two links entered in the app, plus sharing? → A: The **bitmap encodes a single string** (one URL). **Smart routing** happens when that URL is opened in a browser: a small **HTTPS redirect page** (e.g. Firebase Hosting) reads **two** query parameters (or equivalent) and sends **iOS/iPadOS** visitors to the Apple URL and **Android** visitors to the Google Play URL (typically via `navigator.userAgent` or server-side `User-Agent`). The app stores **both** store URLs, a configurable **redirect base URL**, and generates the **one encoded URL** for the QR. Users MUST be able to **share** the QR (image and/or the link) via the system share sheet.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Create, persist, and display QR records (Priority: P1)

A user opens the app, enters a label and the text or URL to encode, saves the record, and sees a scannable QR code for that content. Records are stored remotely so they persist across sessions and devices that use the same backend.

**Why this priority**: Without persisted QR content and a visible code, the product delivers no core value.

**Independent Test**: Create a record with valid payload, relaunch the app (or refresh data), and confirm the same record appears with a correct QR encoding of the payload.

**Acceptance Scenarios**:

1. **Given** the user is on the home flow with connectivity, **When** they submit a new record with non-empty payload and optional title, **Then** the system persists it and displays a QR representing the payload.
2. **Given** at least one saved record exists, **When** the user opens the home flow, **Then** they see their records (or the selected record) with an accurate QR for the stored payload.
3. **Given** the device is offline, **When** the user saves a new record, **Then** the record is **queued locally**, appears in the list as **pending sync**, and **does not** silently claim server persistence until sync succeeds.
4. **Given** queued records exist, **When** connectivity returns, **Then** the system **attempts sync** and updates status to **synced** or **failed** with user-visible feedback.
5. **Given** Firestore write fails while online (rules or server error), **When** the user saves, **Then** the user sees a clear error and local state does not claim success.

---

### User Story 2 - Statistics dashboard (Priority: P2)

A user opens a dashboard screen that summarizes activity: total number of QR records and when the most recent record was **created** (“last activity”; user edits are not in scope).

**Why this priority**: Visibility into usage supports trust and quick sanity checks without opening each record.

**Independent Test**: With a known number of documents in the collection, open the dashboard and verify counts and last-activity time match expectations after creating new records (no user-driven edits).

**Acceptance Scenarios**:

1. **Given** N persisted records, **When** the user opens the dashboard, **Then** the total count shows N.
2. **Given** a new record was just created, **When** the user opens the dashboard, **Then** last activity reflects the latest `createdAt` among records (same as newest record time; user updates are not in scope).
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

### User Story 4 - Smart store QR (one image, two configured links) and share (Priority: P3)

A user enters **two** HTTPS links: **Apple App Store** and **Google Play**. The app builds **one** final URL (the smart redirect URL) that is encoded in the QR. Scanning opens that URL in a browser; a small **hosted HTTPS page** (deployed separately, e.g. Firebase Hosting) redirects **iPhone/iPad** visitors to the Apple link and **Android** visitors to the Play link. The user can **share** the QR as an image and/or share the encoded URL.

**Why this priority**: One printed code for all devices while keeping both destinations explicit in the app.

**Independent Test**: Configure known store URLs and a test redirect base; generate QR; open the encoded URL on iOS and Android browsers and confirm destinations; use share and verify image or URL is received.

**Acceptance Scenarios**:

1. **Given** valid Apple and Play HTTPS URLs and a configured redirect base URL, **When** the user generates the smart store QR, **Then** the encoded string is **one** HTTPS URL within the **2048**-character limit per the redirect contract.
2. **Given** a smart store QR on screen, **When** the user chooses **Share**, **Then** the system share sheet supports sharing the **QR image** and/or the **URL** text.
3. **Given** the redirect page is deployed, **When** a visitor opens the smart URL, **Then** they are routed to the Apple URL on iOS/iPadOS and to the Play URL on Android (subject to normal browser behavior).

---

### Edge Cases

- Empty or whitespace-only payload on save: validation prevents persistence and explains the issue.
- Payload longer than **2048 characters**: validation **blocks** save/queue and explains the limit; encoding must not be attempted for invalid length.
- Offline or flaky network: **writes** go to a **local queue** until sync; **reads** MAY show last known server snapshot plus any **pending** queued items not yet confirmed on the server; dashboard counts MUST reflect **server-confirmed** records when online, and MUST clearly distinguish **pending** items when offline or during sync.
- Sync failure after retries: user sees **failed** state and can retry; no silent drop of queued data without confirmation.
- Conflict on sync (same logical record): unlikely for **creates** only; if duplicate client ids occur, **last successful server write** wins; product documents client-generated ids to avoid collisions.
- Firestore security rules deny access: user sees permission denied or generic failure per UX policy, not a crash.
- Clock skew: “last activity” uses server timestamps where possible to avoid misleading ordering.
- Special characters and international text in payload: QR must encode content as intended for scanners.
- Shared open collection: concurrent **creates** from multiple clients add documents; without auth, malicious or accidental flooding is possible; mitigations are out of scope for this demo.
- **Smart store URL** exceeds **2048** characters after URL-encoding: block with guidance (shorter store links, shorter base URL, or external short link service — product choice).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST let users create a **QrRecord** with a required **payload** (text or URL string) and an optional **title**, with **payload** length **at most 2048 characters** (reject longer input before persistence or enqueue).
- **FR-002**: System MUST persist each **QrRecord** in Cloud Firestore with stable identity and timestamps.
- **FR-003**: System MUST render a QR code bitmap or equivalent that encodes the stored **payload** for each viewed record.
- **FR-004**: System MUST list or navigate among saved records from the home experience so users can return to a previously saved code.
- **FR-004a**: System MUST **not** offer in-app **edit** or **delete** of **QrRecord** content in this release; records are **immutable** after successful save (dashboard “last activity” is based on **creation** time only).
- **FR-005**: System MUST provide a dashboard showing **total record count** and **last activity** derived from each record’s **`createdAt`** (newest creation time wins).
- **FR-006**: System MUST initialize Firebase before presenting UI that depends on backend data.
- **FR-007**: System MUST use a dark theme as the default visual mode for primary screens.
- **FR-008**: System MUST display the QR with a non-blocking animated border/frame around the code area.
- **FR-009**: System MUST detect platform (at minimum Android vs iOS) and expose a correct store listing URL for the app on that platform.
- **FR-009a**: System MUST use **operating-system locale** for user-visible strings where practical and MUST lay out screens in **RTL** when the active locale requires it (minimum: Arabic tested).
- **FR-010**: System MUST handle Firestore and network failures with user-visible feedback and without claiming success when persistence failed.
- **FR-010a**: System MUST support **offline creation** of new records via a **local queue**, **automatic or user-triggered retry** when connectivity returns, and **per-record sync status** (e.g., pending / synced / failed).
- **FR-011**: For this release, the backend MUST operate as an **open shared store**: there is **no per-user isolation**; any client that can reach the collection per security rules sees the same corpus of **QrRecord** documents. A future release MUST revisit authentication and rules before production use where privacy is required.
- **FR-012**: In **smart store QR** mode, the user MUST be able to enter **Apple App Store** and **Google Play** HTTPS URLs, plus a **redirect base URL** (HTTPS) pointing to the deployed redirect page (same origin as the static HTML/JS asset in documentation).
- **FR-013**: The system MUST derive **exactly one** HTTPS string to encode in the QR by composing `redirectBase` with **both** destinations per a **documented contract** (e.g. `?ios=<encoded>&android=<encoded>`); MUST reject if the final string exceeds **2048** characters; MUST persist that string as **`payload`** for the record when saving in this mode.
- **FR-014**: The user MUST be able to **share** the QR using the OS share sheet: **share QR as image** and **share encoded URL as text** (both need not be simultaneous in one tap, but both capabilities MUST exist in the UI).
- **FR-015**: Project documentation MUST include a **deployable static redirect page** (e.g. `store_redirect.html`) and Hosting steps so the smart URL resolves correctly on real devices.

### Key Entities *(include if feature involves data)*

- **QrRecord**: A single saved QR item. Represents user-facing content to encode.
  - **id**: Unique document identifier.
  - **title**: Optional short label for lists and headers.
  - **payload**: Required string to encode (plain text, arbitrary URL, or **computed smart-store URL**).
  - **recordKind** (optional): `generic` | `smartStore` — when `smartStore`, source fields below MAY be stored for audit/display; **encoded value** remains **`payload`**.
  - **appleStoreUrl** / **googlePlayUrl** / **redirectBaseUrl** (optional): Required inputs when creating a **smart store** QR; used only to build **`payload`**.
  - **createdAt**: When the record was first saved (server time when synced; local provisional time may apply until sync).
  - **updatedAt**: Optional; if present, mirrors **`createdAt`** for this release (no user-triggered updates).
  - **syncStatus**: For each item visible in the UI — e.g. **pending** (queued), **synced** (confirmed on server), **failed** (sync error until resolved).
  - **user scoping**: Not used in this release (open shared collection).

### Assumptions & Out of Scope

- **Assumption**: Firestore security rules are configured to match the **open demo** model only for trusted environments; operators accept that **any user can see or overwrite shared data** unless rules are tightened later.
- **Assumption**: Local queue storage is bounded by **reasonable device limits**; if the queue grows large, the user receives a **non-destructive warning** (exact cap is a planning detail, not a business differentiator).
- **Out of scope (this release)**: End-user authentication, per-user record ownership, in-app **edit/delete** of saved records, encryption at rest beyond platform defaults, and compliance attestations (e.g., GDPR operational processes).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A new user can create their first saved QR record and see it rendered within **3 minutes** on a supported device with working network and credentials.
- **SC-002**: After saving **5** distinct records, the dashboard reports **total count = 5** and **last activity** matching the newest timestamp within **one minute** of server time resolution.
- **SC-003**: In usability testing, **90%** of participants successfully complete “create + view QR + find record again after returning to the app” on first attempt without support.
- **SC-004**: On supported Android and iOS builds, **100%** of store-link activations open a valid marketplace URL for the app (no dead links in production configuration).
- **SC-005**: For a configured smart-store QR, **95%** of test users successfully complete **share** to another app and the recipient can open the **URL** or view the **image** without assistance.
