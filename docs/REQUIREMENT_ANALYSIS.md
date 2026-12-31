# Phase 2 — Requirement Analysis (DOCURA)

> **Application:** Docura (`com.example.docura`)  
> **Domain:** Indian Government Services — Document Checklist & Guidance  
> **Platform:** Android (primary), Web (preview)  
> **Architecture:** 100% Offline-First · Zero Login · Privacy-First

---

## 1. Functional Requirements (FR)

| ID | Requirement | Priority | Acceptance Criteria |
| --- | --- | :---: | --- |
| **FR-01** | **Service Directory & Categorization** | Must | Users can browse Indian government services grouped into 5 categories (`Identity & Tax`, `Travel & Mobility`, `Civic & Voting`, `Certificates`, `Welfare & Health`). |
| **FR-02** | **Scenario Selection** | Must | Selecting a service lets the user pick a specific application scenario (e.g., Fresh Adult, Renewal, Minor, Correction) before opening the checklist. |
| **FR-03** | **Document Checklist Display** | Must | Each checklist displays document title, plain-language description, requirement level (`Mandatory`, `Conditional`, `Optional`), and accepted formats (`Original`, `Photocopy`, `Self-Attested`, `Digital / e-Copy`). |
| **FR-04** | **Accepted Alternatives & Validity Rules** | Must | Tapping any document opens a detail sheet showing accepted alternative proofs, validity windows (e.g., bill `< 3 months`), and simple preparation hints. |
| **FR-05** | **Interactive Progress Tracking** | Must | Users can check/uncheck items, view overall & mandatory readiness percentages via a visual ring, and filter by `All`, `Mandatory`, `Optional`, `Missing`, or `Ready`. |
| **FR-06** | **Personal Document Notes** | Should | Users can save short offline notes per document (e.g., `"2 photocopies in blue folder"`). Notes persist across restarts and are cleared on reset. |
| **FR-07** | **My Document Wallet (Cross-Service Reuse)** | Must | Users can mark 14 master proofs (`Have It`, `Needs Renewal`, `Missing`). Starting or syncing a checklist automatically matches and pre-checks wallet proofs. |
| **FR-08** | **Saved Checklists Hub** | Must | Active checklists appear with status (`In Progress`, `Ready to Apply`, `Submitted`), last-updated timestamp, status filters, resume navigation, and delete confirmation. |
| **FR-09** | **Next-Steps Guidance & Rejection Prevention** | Must | Every scenario includes an ordered online/offline step timeline, estimated time, fee range, common rejection mistakes, and copyable official portal/helpline details. |
| **FR-10** | **Unified Offline Search** | Must | Users can search offline across service titles, issuing authorities, tags, scenario names, accepted document alternatives, and FAQs. |
| **FR-11** | **Service Bookmarks** | Should | Users can bookmark frequently referenced services and filter the directory by `Saved`. |
| **FR-12** | **Plain-Text Checklist Export** | Should | Users can preview and copy a formatted plain-text checklist (including checkboxes, notes, and next steps) for printing or sharing with family members. |
| **FR-13** | **Offline Preparation Guides & Helplines** | Should | Dedicated Guide tab offers offline articles (scan standards, self-attestation, DigiLocker tips, day-of-visit folder), official toll-free helplines, and expandable FAQs. |
| **FR-14** | **Accessibility & Local Data Controls** | Must | Users can switch Theme (`System` / `Light` / `Dark`), Text Size (`Normal` / `Large` / `Extra Large`), Simple Mode hints, High-Contrast borders, and clear all saved data with confirmation. |

---

## 2. Non-Functional Requirements (NFR)

| ID | Category | Requirement & Target |
| --- | --- | --- |
| **NFR-01** | **Offline Availability** | 100% of core features (catalog, search, wallet, checklists, guides, helplines, export) must operate with zero internet connection and zero backend calls. |
| **NFR-02** | **Performance** | Cold start under 2 seconds on mid-range Android devices; instant (`< 100 ms`) offline search filtering across the local catalog. |
| **NFR-03** | **Reliability & Persistence** | All checklist progress, notes, wallet statuses, bookmarks, and preferences persist locally via versioned JSON keys and degrade gracefully on malformed/missing storage payloads. |
| **NFR-04** | **Scalability** | Adding a new government service, scenario, or master document requires only structured data entries under `lib/core/data/` without modifying UI or controller logic. |
| **NFR-05** | **Maintainability** | Strict separation between UI (`screens/`, `widgets/`), design system (`theme/`), state (`providers/`), domain models (`models/`), catalog (`core/data/`), utilities (`utils/`), and storage (`services/`). Static analysis must report 0 issues. |
| **NFR-06** | **Privacy & Security** | Zero user accounts, zero analytics/telemetry, zero network permissions required for core flows, and strict policy against collecting actual ID numbers or document scans. |
| **NFR-07** | **Accessibility** | WCAG AA contrast targets, minimum `48×48 dp` interactive touch targets, scalable text up to `1.3×` without overflow, icon+label status cues (never color-only), and screen-reader `Semantics`. |
| **NFR-08** | **Compatibility** | Supports Android API levels provided by Flutter's default configuration and responsive layouts across compact phones (`360 dp`), standard phones, and wide/tablet screens (`600+ dp`). |

---

## 3. Target Users & Needs

| User Group | Primary Context | Core Pain Points | Docura Value |
| --- | --- | --- | --- |
| **College Students (17–24)** | Scholarships, entrance exams, passports, PAN cards | Unsure which certificate format (State vs. Central) or renewal validity applies | Scenario-specific rules, alternative proofs, printable export |
| **Working Professionals (25–50)** | Address updates after relocation, DL renewal, family passport | Limited time for repeat visits to PSK, RTO, or Seva Kendras | Fast offline search, Document Wallet reuse, online/offline step timelines |
| **Senior Citizens / Low-Vision Users** | Ayushman Bharat, pension/KYC proofs, Aadhaar updates | Dense government portals, tiny fonts, technical jargon | Adjustable `Large` / `Extra Large` text, High-Contrast borders, Simple Mode hints |
| **Rural & First-Time Applicants** | Ration card, birth/income/caste certificates on weak data | Unreliable connectivity, unfamiliar office workflows, agent misinformation | 100% offline catalog, clear `Free` / nominal fee guidance, official helplines |
| **Family Organizers / Caregivers** | Preparing paperwork for parents or children | Tracking multiple applications simultaneously without mixing up originals | Multi-checklist dashboard, per-document notes, shareable text summary |

---

## 4. Essential Features Scope

### Delivered in v1.0.0 (Core)
- 12 Indian government services with 22 tailored application scenarios
- 14 master wallet documents with automatic cross-service matching
- Interactive document checklists with filters, notes, progress ring, and reset/submitted states
- Next-steps timelines, common rejection fixes, official portals, and copyable helplines
- Unified offline search + preparation guides + FAQs
- Plain-text summary export and full accessibility settings (`Light`/`Dark`/`System`, text scaling, Simple Mode, High Contrast)

### Planned Future Scope (Post-v1.0)
- Regional language localization (Hindi, Tamil, Kannada, Telugu, Marathi)
- State-specific packs for localized revenue certificate rules
- Optional on-device local reminders for expiring documents (e.g., DL, Income Certificate)
- Optional encrypted local backup/restore file (user-initiated, still zero cloud)

---

## 5. Key User Journeys

### Journey 1 — First-Time Passport Applicant (Student)
1. Opens **Docura** (offline) → taps **Services** → selects **Indian Passport**.
2. Reviews authority, fee range, and timeline → selects **Fresh Adult (36 Pages)**.
3. Taps **Open Document Checklist** → filters **Mandatory** → checks `Proof of Present Address` and `Proof of Date of Birth`.
4. Taps `Non-ECR Proof` to check accepted alternatives and adds a note: `"Take 10th original + 2 A4 copies"`.
5. Opens **Next Steps Guide** to verify PSK steps and common mistakes, then copies the plain-text checklist summary.

### Journey 2 — Cross-Service Reuse with Document Wallet
1. Opens **My Document Wallet** from Home or Checklists.
2. Marks `Aadhaar Card`, `PAN Card`, and `10th Certificate` as **Have It**.
3. Opens **PAN Card → New Individual** or **Voter ID → Form 6**.
4. Docura automatically pre-checks matched proofs and highlights `In Wallet` badges, reducing duplicate effort.

### Journey 3 — Senior Citizen Using Accessible Reading Mode
1. Taps the **Settings / Tune** icon on Home or Guide.
2. Switches **Text size** to **Extra Large**, enables **High-Contrast Borders**, and keeps **Simple Mode Hints** enabled.
3. Reads **Ayushman Bharat Card** requirements comfortably with crisp borders and plain-language tips.

### Journey 4 — Offline Search by Document Proof
1. Opens **Search** from Home or Services.
2. Types `"birth certificate"` or `"utility bill"`.
3. Immediately sees matching services, scenarios, and FAQs without network access, then jumps straight to the relevant checklist.

---

## 6. Application Limitations

- **Indicative Rules Only:** Government fees, portal URLs, and minor state-level procedures change periodically. Docura includes clear disclaimers reminding users to confirm final requirements on the official portal.
- **No Document Scanning or Cloud Backup:** By design, Docura does not store scanned PDFs/images or sync data across devices.
- **English-Only UI (v1.0):** Plain-language phrasing and Simple Mode help readability, while full Indian regional-language translations are queued for future releases.
- **Single-Device State:** Progress lives inside local app storage; clearing app data or uninstalling removes saved checklists.

---

## 7. Privacy Requirements

| Area | Requirement | Implementation |
| --- | --- | --- |
| **Sensitive Identifiers** | Never ask for or store Aadhaar, PAN, Passport, Voter ID, or bank account numbers | Zero ID input fields anywhere in the app |
| **Data Storage** | Local on-device persistence only | Versioned `SharedPreferences` JSON keys (`docura_*_v1`) |
| **Network Transmission** | Zero outbound telemetry, analytics, or advertising | No HTTP clients, no analytics SDKs |
| **Account Requirement** | Zero login, signup, phone OTP, or email collection | Instant offline access on launch |
| **User Control** | Full right to erase local data in one flow | **Settings → Clear all saved data** with explicit confirmation dialog |
| **Repository Hygiene** | Never commit secrets, keystores, `local.properties`, or local logs | Enforced via `.gitignore` |

---

## 8. Accessibility Needs

1. **Readable Typography:** Clear Material 3 type hierarchy with generous line height (`1.2–1.45×`) and minimum `11–12 sp` metadata labels.
2. **Scalable Text:** User-selectable scaling (`1.0× Normal`, `1.15× Large`, `1.3× Extra Large`) applied cleanly via `MediaQuery.textScaler`.
3. **Accessible Colour & Contrast:** Civic teal primary (`#0B5D6B`) on calm neutral light (`#F5F7F9`) and high-contrast dark (`#0E1518`) surfaces, plus optional High-Contrast card/control borders (`1.5 px`).
4. **Never Color-Only Signalling:** Every requirement level, wallet state, and checklist status pairs colour with text labels and/or icons.
5. **Generous Touch Targets:** Buttons, checkboxes, chips, and icon actions maintain minimum `48 dp` interactive hit areas.
6. **Screen-Reader Semantics:** Custom widgets (`ProgressRing`, checkboxes, status badges, icon buttons) expose meaningful `Semantics` labels and tooltips.
7. **Cognitive Clarity (Simple Mode):** Toggleable plain-language hints reduce legal/bureaucratic jargon for first-time applicants.
