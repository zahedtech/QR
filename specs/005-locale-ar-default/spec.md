# Feature Specification: Device Locale with Arabic Default

**Feature Branch**: `005-locale-ar-default`  
**Created**: 2026-04-06  
**Status**: Draft  
**Input**: User description (Arabic): «ويكون على حسب الجهاز ولو مفيش يكون عربيي الافتراضي» — The experience should follow the **device language**; when there is no usable device locale (unknown, not supported, or unavailable), **Arabic** is the **default** language. Arabic should be added as a full part of the product alongside existing languages.

## Clarifications (recorded 2026-04-06)

| Topic | Decision |
|--------|----------|
| **Refresh after system language change** | When the user changes **system language** and **returns to the app** (foreground / **resume**), the interface MUST **re-evaluate** locale and update visible strings so the UI matches the device **without requiring a cold start only**. |

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Match the device language when supported (Priority: P1)

When the user opens the product on a phone or tablet whose **system language** is one the product supports (including **Arabic** and **English**), the **interface language** (labels, navigation, primary messages) follows that system language without making the user pick a language first.

**Why this priority**: Expectation on mobile is “my app speaks my phone’s language.”

**Independent Test**: Set device language to Arabic → open app → UI is Arabic. Set to English → UI is English.

**Acceptance Scenarios**:

1. **Given** the device language is **Arabic**, **When** the user launches the product, **Then** on-screen text for all covered strings appears in **Arabic**.
2. **Given** the device language is **English**, **When** the user launches the product, **Then** on-screen text for all covered strings appears in **English**.
3. **Given** a covered language, **When** the user navigates main screens, **Then** language stays consistent until the **system language** changes; **When** the user **resumes** the app after such a change, **Then** the UI reflects the new device language per **Clarifications**.

---

### User Story 2 - Arabic as default when device locale is missing or unsupported (Priority: P1)

If the system **does not report** a usable locale, or reports a language the product **does not support yet**, the product uses **Arabic** as the **default** interface language (not English-only), so Arabic-first users are never left with a wrong default.

**Why this priority**: Explicit stakeholder requirement; avoids silent fallback to English-only.

**Independent Test**: Simulate or use a device/emulator with unsupported or ambiguous locale → first launch shows Arabic for covered strings.

**Acceptance Scenarios**:

1. **Given** no reliable device language (or unsupported), **When** the user opens the product for the first time, **Then** the interface is **Arabic** for all covered strings.
2. **Given** an unsupported device language, **When** the user uses the product, **Then** primary navigation and labels remain **Arabic** unless the user later changes device language to a supported one (then Story 1 applies).

---

### User Story 3 - Arabic parity for new and existing strings (Priority: P2)

As new screens or messages are added (including work tied to other features such as saved QR catalog), **Arabic** strings are maintained alongside other languages so neither language feels like a partial translation.

**Why this priority**: “Arabic on the plan” implies ongoing parity, not a one-off.

**Independent Test**: Review checklist of main flows in Arabic; no blank or English-only gaps in covered areas.

**Acceptance Scenarios**:

1. **Given** a feature ships with user-visible text, **When** the release is reviewed, **Then** Arabic equivalents exist for every string that is shown in another supported language.
2. **Given** Arabic UI, **When** the user reads screens with mixed numerals/Latin URLs, **Then** layout remains readable (see Assumptions for direction).

---

### Edge Cases

- User switches **system language** while the app is backgrounded: on **resume** (return to foreground), the interface **updates** to match the new system language per **Clarifications** (not deferred to cold start only).
- **Mixed content**: Store URLs and codes may stay Latin; surrounding UI remains in the active interface language.
- **Accessibility**: Font sizes and contrast remain usable in both Arabic and English layouts.
- **First install vs upgrade**: Defaulting rules apply consistently so users are not trapped in English after an update.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The product MUST select the **interface language** from the **device language** when that language is among the **supported** set (at minimum **Arabic** and **English**).
- **FR-002**: When the device language is **absent**, **unknown**, or **not supported**, the product MUST default the interface language to **Arabic**.
- **FR-003**: The product MUST provide **Arabic** user-visible strings at **parity** with other supported languages for all in-scope screens and flows defined for this release.
- **FR-004**: The product MUST use **layout and reading direction** appropriate for Arabic when Arabic is active (e.g. right-to-left where applicable for UI chrome), without breaking mixed Latin/URL content.
- **FR-005**: The product MUST avoid exposing raw language codes to end users; language changes should feel automatic from the device unless a future release adds explicit in-app language settings (out of scope unless specified).
- **FR-006**: After the user changes **system language** and **resumes** the app, the product MUST **refresh** the effective **interface language** so visible strings match the device (see **Clarifications**).

### Key Entities *(include if feature involves data)*

- **SupportedLocaleSet**: The logical set of languages the product honors (minimum: Arabic, English).
- **UserFacingString**: Any label, button, or message shown in the interface; must have an Arabic equivalent when another language has one.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a sample of **reference devices** set to **Arabic** and **English**, **100%** of covered acceptance paths show **only** the expected language for primary UI text, including after **system language change** and **app resume** per **Clarifications**.
- **SC-002**: In **100%** of tests for **unsupported or missing** device locale, the first-launch interface is **Arabic** for covered strings.
- **SC-003**: Localization review: **100%** of strings in the release checklist have **Arabic** entries where English (or another language) exists.
- **SC-004**: **90%** of testers in a short Arabic-only run report that navigation and key actions are **understandable without switching to English** (survey or rubric).

## Assumptions

- **English** remains supported because the product already ships English strings; this feature **adds** Arabic as a peer default, not a replacement for all users.
- **In-app language picker** is **out of scope** unless a follow-up spec adds it; behavior is **device-driven** plus **Arabic fallback**.
- **Related features**: Saved QR catalog (004) and others should **inherit** these rules when their UI copy is added or updated.

## Relation to Other Work

- Complements **[004-saved-qr-catalog](../004-saved-qr-catalog/spec.md)** and global product UX: any new screens must ship with **Arabic** strings under **FR-003**.
