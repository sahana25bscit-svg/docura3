# Docura

> **Domain:** Government Services (India & Tamil Nadu) — Document Checklist & Guidance  
> **Platform:** Android (Flutter) · Web Preview  
> **Package ID:** `com.example.docura`  
> **Latest Release:** `v1.0.0` (`apk/docura-1.0.0.apk` — `49.3 MB` / `51,701,759 bytes`, gitignored)  
> **Mode:** 100% Offline-First · Zero Login · Independent Application · Privacy-First

---

## Description

**Docura** is an independent, offline-first mobile application built with Flutter and Dart that helps Indian citizens identify, organize, and track the documents required for everyday government services. Users select a specific service and application scenario (**New Application**, **Correction**, **Renewal**, or **Replacement**) to see clear mandatory, conditional, and optional requirements with accepted alternatives and format standards (`Original`, `Photocopy`, `Self-Attested`, `Digital / e-Copy`). Citizens can mark documents ready, keep personal preparation notes (with local safety warnings against typing ID numbers or OTPs), reuse proofs across services via **My Document Wallet**, read a plain-language **Document Glossary**, and review **authoritative Indian & Tamil Nadu government source references** verified on `31 Dec 2026`. All progress persists locally on the device using versioned `SharedPreferences` JSON payloads.

> **Disclaimer:** Docura is an **independent** checklist and guidance app. It is **not** affiliated with, endorsed by, or operated by the Government of India or the Government of Tamil Nadu. Always submit applications only on official `.gov.in` / `.tn.gov.in` portals.

---

## Key Features (Phases 1–25)

- **Branded Splash & 3-Step Onboarding:** Smooth startup animation and onboarding explaining purpose, scenario-based checklists, and offline progress tracking (`docura_onboarding_v1`).
- **Home Dashboard & Persistent Navigation:** **Home**, **Explore**, **My Checklists**, and **Guide & Info** tabs preserving state with `IndexedStack` and returning to Home on system Back via `PopScope`.
- **14 Government Services (28 Scenarios):** Aadhaar Card (incl. PVC Replacement), PAN Card, Indian Passport, Driving Licence, Voter ID / EPIC (incl. Replacement), Birth Certificate, Community / Caste Certificate (`REV-101`), Income Certificate (`REV-103`), Nativity Certificate (`REV-102`), Legal Heir Certificate, Ration Card, Domicile Certificate, Marriage Certificate, and Ayushman Bharat (PM-JAY).
- **Unified Search & Multi-Filters:** Keyword search, persisted **Recent Searches** (`docura_recent_searches_v1`), Category filters, Application Mode filters (`Online`, `Offline`, `Online + Visit`), Saved filters, Reset controls, meaningful empty states, and responsive 2-column grid on tablets/web.
- **Service Details & Scenario Selection:** Descriptions, eligibility, application modes, copyable official portal links, explicit **Verification Required** banners, and `ScenarioType` filters.
- **Interactive Checklists & Readiness:** Separate `All`, `Mandatory`, `Conditional`, `Optional`, `Missing`, and `Ready` filters with live counts; overall progress ring + mandatory progress bar; saved checklist renaming (`customTitle`), deletion, safe `resolveTarget` routing, orphan fallback removal, and `All` / `In Progress` / `Ready` saved filters.
- **Personal Notes & Privacy Guard:** Per-checklist and per-document offline preparation notes with local regex warnings if text resembles Aadhaar, PAN, passwords, or OTPs (nothing leaves the device).
- **My Document Wallet:** Track 14 master proofs (`Have It`, `Needs Renewal`, `Missing`) to auto-match and pre-check proofs across checklists.
- **Guide, Document Glossary & Verified Sources:** 16-term searchable offline glossary, preparation articles, copyable official helplines, FAQs, **Privacy & Transparency** screen, and verified source register dated `31 Dec 2026`.
- **Accessibility & Material 3:** System / Light / Dark themes, `Normal (1.0×)` / `Large (1.15×)` / `Extra Large (1.3×)` text scaling, Simple Mode hints, High-Contrast borders, `48 dp` minimum touch targets, `Semantics` labels, and `ResponsiveContainer` (`≤ 840 dp`).
- **Plain-Text Summary Export:** Copyable checklist summary including checkboxes, document notes, preparation notes, and next steps.

---

## Architecture & Project Structure

```text
.
├── Source-Code/
│   ├── android/                   # Android Gradle KTS project (0 sensitive runtime permissions)
│   ├── web/                       # Web preview shell & PWA manifest
│   ├── lib/
│   │   ├── core/                  # Constants, enums & offline compiled catalog/glossary/sources
│   │   ├── models/                # Immutable domain models & JSON serialization
│   │   ├── providers/             # DocuraController (ChangeNotifier + graceful storage fallback)
│   │   ├── routes/                # AppRoutes navigation helpers
│   │   ├── screens/               # 15 screens (Splash, Onboarding, Home, Explore, Detail, Checklist, Next Steps, Checklists, Wallet, Guide, Glossary, Article, Search, Settings, Privacy)
│   │   ├── services/              # DocuraStorage interface + SharedPrefsStorageService
│   │   ├── theme/                 # AppColors, AppTypography, AppSpacing, AppTheme (M3 Light/Dark)
│   │   ├── utils/                 # ReadinessUtils, ExportFormatter, PrivacyGuard, AppFormatters
│   │   └── widgets/               # Reusable accessible cards, rings, badges, sheets & ResponsiveContainer
│   └── test/                      # Unit, catalog, controller, design system & widget tests
├── docs/
│   ├── PROJECT_UNDERSTANDING.md   # Phase 1 — Problem, personas & user flows
│   ├── REQUIREMENT_ANALYSIS.md    # Phase 2 — FR/NFR, journeys, privacy & accessibility
│   ├── PROJECT_SETUP.md           # Phase 3 — Flutter setup, deps & best practices
│   ├── SYSTEM_ARCHITECTURE.md     # Phase 4 — Layered modular offline architecture
│   ├── DESIGN_SYSTEM.md           # Phase 5 — Colours, typography, spacing & components
│   ├── GOVERNMENT_SOURCES.md      # Phase 19 — Verified India & TN source register (31 Dec 2026)
│   └── SERVICE_TAXONOMY.md        # Indian service checklist taxonomy
├── assets/screenshots/            # Development screenshot (01-app-shell.png)
├── apk/                           # Local release APK destination (binaries gitignored)
├── CHANGELOG.md                   # Complete phase-by-phase commit progression
└── README.md                      # Project overview, verification & release guide
```

---

## Screenshots

| App Shell Preview |
| :---: |
| ![Docura App Shell](assets/screenshots/01-app-shell.png) |

---

## Installation & Build Instructions

```bash
# 1. Clone the repository
git clone https://github.com/sahana25bscit-svg/docura3.git
cd docura3/Source-Code

# 2. Install dependencies
flutter pub get

# 3. Verify static analysis & tests
flutter analyze
flutter test

# 4. Run locally
flutter run              # Android device or emulator
flutter run -d chrome    # Quick web preview

# 5. Build Release APK
flutter build apk --release
```

---

## Verification & Release Results

| Check | Command | Actual Result |
| --- | --- | --- |
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 4.6s)` |
| Automated Tests | `flutter test` | **PASS** — `36/36 tests passed` (`catalog`, `controller`, `models_and_utils`, `design_system`, `phases_6_to_10`, `phases_11_to_15`, `phases_16_to_25`, `widget`) |
| Release APK Build | `flutter build apk --release` | **PASS** — `49.3 MB` (`51,701,759 bytes`) in `223.0s` (copied to `apk/docura-1.0.0.apk`, excluded from Git) |
| Icon Tree-Shaking | Release build | `MaterialIcons-Regular.otf`: `1,645,184` → `15,060 bytes` (**99.1% reduction**) |
| Privacy & Permissions | `AndroidManifest.xml` audit | Zero sensitive runtime permissions; zero network/analytics SDKs |

---

## Limitations & Future Scope

- **Indicative Guidance:** Fees, forms, and minor state-level procedures change periodically; confirm on the official `.gov.in` / `.tn.gov.in` portal before submitting.
- **No Document Scans or Cloud Sync:** By design, Docura does not store scanned PDFs/images, actual ID numbers, or cloud backups; clearing app data removes local checklists.
- **English-Only UI (v1.0):** Tamil, Hindi, Kannada, Telugu, and Marathi localizations are planned for future releases.
- **Debug Signing in Gradle Release Config:** Before Play Store publication, configure a private release keystore outside version control.
