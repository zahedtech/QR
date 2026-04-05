# Feature Specification: Smart QR Page, Share/Download, and Scan Statistics

**Feature Branch**: `002-smart-qr-stats`  
**Created**: 2026-04-05  
**Status**: Draft  
**Input**: User description: "Smart QR page (RTL): Apple and Play store URL inputs, visual flow (one QR to device check to App Store or Play), generated QR with download and share; no HTML code tab and no how-to tab; statistics section showing total scans, iPhone scans, and Android scans"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Configure stores and generate one smart QR (Priority: P1)

A user enters a valid **Apple App Store** URL and a **Google Play** URL, then generates a **single** QR code that encodes the smart redirect destination. The screen layout clearly shows **one QR**, then **device type check**, then routing to **App Store** (iOS) or **Google Play** (Android), matching the intended marketing flow.

**Why this priority**: Core value is one code for all devices with correct store destinations.

**Independent Test**: Enter two known-good HTTPS store URLs, generate, and verify the QR encodes exactly one HTTPS string that resolves per the smart-redirect behavior.

**Acceptance Scenarios**:

1. **Given** both store fields contain valid HTTPS URLs, **When** the user requests generation, **Then** the system produces a scannable QR for the combined smart link and shows it in the result area with supporting caption that it points to the smart redirect experience.
2. **Given** one or both URLs are invalid or empty per validation rules, **When** the user requests generation, **Then** the system blocks generation and explains what to fix.
3. **Given** a successful generation, **When** the user views the page, **Then** there is **no** “HTML code” section and **no** “how to use” section anywhere on this screen.

---

### User Story 2 - Download and share the QR (Priority: P1)

A user downloads the QR as an **image file** and/or uses **share** to send the QR image or the encoded link through the device or browser share affordances.

**Why this priority**: Distribution and campaigns require export and sharing.

**Independent Test**: After generation, use download and share; confirm a usable image file and that share recipients can receive the image or link as offered.

**Acceptance Scenarios**:

1. **Given** a QR is visible, **When** the user chooses **download image**, **Then** the system saves or offers a standard raster image of the QR at a legible resolution.
2. **Given** a QR is visible, **When** the user chooses **share**, **Then** the system presents the platform share experience with at least **image** and/or **link** sharing as defined by the product (both capabilities must exist on supported platforms).
3. **Given** download or share fails (permission, storage, or platform limitation), **When** the action completes with error, **Then** the user sees a clear message without silent failure.

---

### User Story 3 - Scan statistics (total, iPhone, Android) (Priority: P2)

A user opens a **statistics** area on the same product experience and sees: **how many times** the smart code was used (opened/scanned leading to the redirect), **how many** of those are attributed to **iPhone/iPad**, and **how many** to **Android**. Numbers update within an acceptable freshness window after new activity.

**Why this priority**: Trust and campaign tuning require visibility into adoption by platform.

**Independent Test**: With controlled simulated or test traffic, verify totals increase consistently and platform splits match expected classification rules.

**Acceptance Scenarios**:

1. **Given** traffic exists, **When** the user opens statistics, **Then** they see **total scans**, **iPhone/iPad count**, and **Android count** as non-negative integers.
2. **Given** no traffic yet, **When** the user opens statistics, **Then** counts show **zero** (or empty-state copy) without error.
3. **Given** new qualifying events occur, **When** the user refreshes or returns later, **Then** numbers reflect updated aggregates within the product’s stated freshness expectation.

---

### Edge Cases

- Very long store URLs: generation must respect the **maximum encoded string length** for QR (product limit); user is guided to shorten links if needed.
- Ambiguous devices (desktop browser, in-app webviews): classification rules MUST be documented (e.g., counted as “other” or excluded) so totals reconcile with **total ≥ iOS + Android** or explicit “other” bucket — **for this release**, desktop/unknown may roll into **total** only or a separate line; **minimum** is the three headline metrics the user asked for.
- Duplicate rapid opens by the same user: product MAY deduplicate or not; if not, document that totals are **gross** events.
- Offline viewing of statistics: show last known aggregates or a clear offline message.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The experience MUST present **two** inputs for **Apple App Store** and **Google Play** URLs with clear labels and recognizable affordances (e.g., brand icons optional).
- **FR-002**: The experience MUST include a primary action to **generate** the smart QR after inputs validate.
- **FR-003**: The experience MUST show a **visual flow** diagram or equivalent (e.g., “one QR” → “device check” → **iOS → App Store** and **Android → Google Play**) that matches the conceptual behavior.
- **FR-004**: The experience MUST **not** expose an **HTML code** tab, panel, or section on this screen.
- **FR-005**: The experience MUST **not** expose a **how to use** tab, panel, or section on this screen.
- **FR-006**: The experience MUST render a **QR code** for the single encoded smart URL and short explanatory text that it targets the smart redirect page.
- **FR-007**: The user MUST be able to **download** the QR as an **image**.
- **FR-008**: The user MUST be able to **share** the QR (image and/or link) via the platform-appropriate share flow.
- **FR-009**: The product MUST record **scan or open events** for the smart link sufficient to compute **total**, **iPhone/iPad**, and **Android** counts per documented classification rules.
- **FR-010**: The statistics area MUST display **total scans**, **iPhone/iPad scans**, and **Android scans** as whole numbers with labels understandable to non-technical users (Arabic RTL supported where the product is localized).

### Key Entities *(include if feature involves data)*

- **StoreLinkPair**: Apple URL, Google Play URL (validated HTTPS app-store targets).
- **SmartQrSession** (conceptual): The generated single encoded URL and its QR rendering; immutable after generation until user regenerates (if allowed).
- **ScanAggregate**: Rolling counts for total and per-platform buckets used by the statistics view.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can go from empty fields to a **generated QR** with **download** and **share** available in **under 2 minutes** on a supported device/browser in normal conditions.
- **SC-002**: In usability tests, **90%** of participants locate **statistics** and correctly interpret **total / iPhone / Android** without moderator help.
- **SC-003**: After **100** synthetic qualifying scan events with known platform mix, reported **totals** match expected aggregates within **5%** tolerance or exact match if classification is deterministic in test.
- **SC-004**: **100%** of moderated tests confirm absence of **HTML** and **how-to** sections on the specified screen.

## Assumptions

- A **smart redirect endpoint** exists or will exist so the single encoded URL can branch by device; this feature specifies the **client-facing page** and **statistics presentation**, not the redirect implementation details.
- **RTL** and Arabic strings are supported to match the reference aesthetic and primary audience.
- Scan statistics rely on **server-side or edge-logged events** from the redirect page or equivalent; the app or web client **reads** aggregates the operator configures.
