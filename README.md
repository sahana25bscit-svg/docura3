# Docura

> **Domain:** Government Services (India) — Document Checklist & Next-Step Guidance  
> **Platform:** Android (Flutter) + Web preview  
> **Package ID:** `com.example.docura`  
> **Latest Version:** `v1.0.0`  
> **Mode:** 100% Offline-First · Zero Login · Privacy-First

---

## Description

Docura is an offline-first mobile application built with Flutter and Dart that helps Indian citizens identify, organize, and track the documents required for everyday government services. Instead of searching across scattered portals, users select a specific service and application scenario (for example, Fresh Adult Passport vs. Minor Passport, or New PAN vs. Correction) to see clear mandatory, conditional, and optional requirements. Citizens can mark documents ready, keep personal reminder notes, reuse proofs across services via **My Document Wallet**, and follow step-by-step next steps with common rejection fixes and official helplines. All catalogs and guides are bundled offline, and progress is stored strictly on the device using `SharedPreferences`. Docura uses a calm, accessible Material 3 interface with light/dark themes, adjustable text sizes, Simple Mode plain-language hints, and high-contrast borders. It never asks for or stores actual ID numbers or uploaded document scans.

---

## Key Features

- **Branded Splash & Onboarding:** Animated offline-first splash screen and 3-step onboarding explaining purpose, scenario-based checklists, and progress tracking (completion persisted locally).
- **14 Indian Government Services (28 Scenarios):** Aadhaar Card, PAN Card, Indian Passport, Driving Licence, Voter ID (EPIC), Birth Certificate, Community / Caste Certificate, Income Certificate, Nativity Certificate, Legal Heir Certificate, Ration Card, Domicile Certificate, Marriage Certificate, and Ayushman Bharat (PM-JAY) — covering **New Application**, **Correction**, **Renewal**, and **Replacement** scenarios.
- **Scenario-Driven Checklists:** Mandatory, Conditional, and Optional badges with format labels (`Original`, `Photocopy`, `Self-Attested`, `Digital / e-Copy`), accepted alternatives, validity notes, and plain-language hints.
- **My Document Wallet (Cross-Service Readiness):** Track 14 master proofs once (`Have It`, `Needs Renewal`, `Missing`) to auto-match and pre-check documents across checklists — without storing any ID numbers.
- **Interactive Tracking, Rename & Readiness:** Overall progress ring + mandatory readiness progress bar, separate checklist filters (`All`, `Mandatory`, `Conditional`, `Optional`, `Missing`, `Ready`), saved checklist renaming & deletion with safe route resolution, and `All` / `In Progress` / `Ready` saved filters calculated strictly from mandatory documents.
- **Next Steps & Common Rejection Mistakes:** Ordered online/offline action timelines, estimated fees and timelines, appointment tips, and copyable official portals and helplines.
- **Unified Offline Search & Filters:** Keyword search, persisted recent searches, category filters, application mode filters (`Online`, `Offline`, `Online + Visit`), saved-item filters, reset controls, meaningful empty states, and responsive phone/tablet grid layouts.
- **Plain-Text Summary Export:** Preview and copy a printable checklist summary with notes and next steps to share with family members.
- **Accessibility & Material 3 Design:** System / Light / Dark themes, Normal / Large / Extra Large text scaling, Simple Mode hints toggle, and High-Contrast Borders toggle.

---

## Technology Used

| Category | Technology |
| --- | --- |
| **Framework & Language** | Flutter `3.50.4`, Dart `3.14.4` |
| **UI System** | Material 3 (`package:material_ui/material_ui.dart`), light & dark themes |
| **State Management** | `ChangeNotifier` (`DocuraController`) + `ListenableBuilder` |
| **Offline Persistence** | `shared_preferences` (`dart:convert` versioned JSON payloads) |
| **Testing & Quality** | `flutter analyze`, `flutter_test` (unit, catalog, controller & widget tests) |
| **Version Control** | Git, GitHub (40-commit staged progression) |

---

## Project Structure

```text
.
├── Source-Code/            # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
│   └── lib/
│       ├── core/           # Constants, enums, offline Indian service & guidance catalog
│       ├── models/         # Typed domain models & JSON serialization
│       ├── providers/      # DocuraController state management
│       ├── routes/         # App navigation helpers
│       ├── screens/        # Home, Services, Detail, Checklist, Next Steps, Wallet, Guide, Search, Settings
│       ├── services/       # SharedPreferences offline storage layer
│       ├── theme/          # Civic Material 3 palette, typography, light/dark themes
│       ├── utils/          # Readiness calculator, export formatter, date helpers
│       └── widgets/        # Reusable accessible cards, rings, badges, sheets & timeline
├── docs/                   # Phase specifications & architecture docs
│   ├── PROJECT_UNDERSTANDING.md  # Phase 1 — Problem, personas & user flows
│   ├── REQUIREMENT_ANALYSIS.md   # Phase 2 — FR/NFR, journeys, privacy & accessibility
│   ├── PROJECT_SETUP.md          # Phase 3 — Flutter setup, deps & best practices
│   ├── SYSTEM_ARCHITECTURE.md    # Phase 4 — Layered modular offline architecture
│   ├── DESIGN_SYSTEM.md          # Phase 5 — Colours, typography, spacing & components
│   └── SERVICE_TAXONOMY.md       # Indian service checklist taxonomy
├── apk/                    # Release build destination notes
├── IMPLEMENTATION_PLAN.md  # Full architecture & roadmap
├── CHANGELOG.md            # Commit progression summary
└── README.md               # Project overview & verification
```

---

## Getting Started

```bash
cd Source-Code
flutter pub get
flutter run                # Android device or emulator
flutter run -d chrome      # Quick web preview
```

### Build Release APK / AAB
```bash
cd Source-Code
flutter build apk --release
flutter build appbundle --release
```

---

## Verification Results

| Check | Command | Result |
| --- | --- | --- |
| Static Analysis | `flutter analyze` | **PASS** — `No issues found! (ran in 3.8s)` |
| Unit, Catalog, Controller, Design, Phase 6–15 & Widget Tests | `flutter test` | **PASS** — `28/28 tests passed` |
| Offline First & Privacy | Code audit | Zero network calls; no ID numbers or scans stored |

---

## Disclaimer & Future Scope

- **Disclaimer:** Docura provides indicative offline-first checklists for Indian government services. Fees, forms, and state-specific rules may change; always verify final details on the referenced official portal.
- **Future Scope:** Multi-language UI (Hindi, Tamil, Kannada, Telugu, Marathi), local reminder notifications for renewals, and downloadable state-specific packs.
