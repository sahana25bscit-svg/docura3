# Docura — Implementation Plan

> **App Name:** Docura (`docura`)
> **Package ID:** `com.example.docura`
> **Domain:** Government Services (India) — Document Checklist & Guidance
> **Technology:** Flutter & Dart (Material 3)
> **Platform:** Android (primary), Web (preview)
> **Mode:** 100% Offline-First, Zero Login, Privacy-First

---

## 1. Goal (Restated from Statement & Outcome)

Indian citizens often struggle to find accurate, consistent information about which documents are required for common government services (Aadhaar, PAN, Passport, Driving Licence, Voter ID, Ration Card, Income/Caste/Domicile Certificates, Birth/Marriage Certificates, Ayushman Bharat).

**Docura** is a simple, accessible, offline-first Flutter mobile application that helps citizens:
- **Identify** the exact mandatory and optional documents for a chosen service and application scenario.
- **Organize** documents using a personal offline Document Wallet and per-document notes.
- **Track** readiness progress across multiple active applications with persistent local storage.
- **Act** using tailored step-by-step next steps, format standards, common rejection fixes, and helpline references — all without internet access.

---

## 2. Core Screens & Bottom Navigation

### Bottom Navigation (4 Destinations — Material 3 `NavigationBar`)
| Index | Label | Screen | Purpose |
| :---: | --- | --- | --- |
| 0 | **Home** | `DashboardScreen` | Readiness overview, resume active checklists, popular services, quick wallet access |
| 1 | **Services** | `ServicesScreen` | Browse, filter by category, bookmark, and search Indian government services |
| 2 | **Checklists** | `ChecklistsScreen` | Saved application checklists with status filters + link to Document Wallet |
| 3 | **Guide** | `GuideScreen` | Offline application tips, document standards, common mistakes, helplines & settings |

### Secondary Screens
- `ServiceDetailScreen` — Service summary (authority, time, fee range, validity) + interactive **Scenario Selector** + overview of next steps & common mistakes.
- `ChecklistDetailScreen` — Interactive checklist for a service + scenario with filters (All, Mandatory, Optional, Missing, Ready), wallet auto-match tags, personal notes, progress ring, reset/complete controls, and plain-text export.
- `NextStepsScreen` — Tailored step-by-step action timeline, readiness gate summary, appointment tips, rejection pitfalls, and official helpline info.
- `DocumentWalletScreen` — Personal master document tracker ("Already Have", "Needs Renewal", "Missing") that computes readiness across all services without storing sensitive ID numbers.
- `GuideArticleScreen` — Focused reader view for offline preparation guides and standards.
- `SearchScreen` — Unified offline search across services, scenarios, documents, and FAQs.
- `SettingsScreen` — Theme (System/Light/Dark), Text Size (Normal/Large/Extra Large), Simple Mode hints, High Contrast borders, Data Reset, and Privacy/About disclaimer.

---

## 3. Data Model & Offline-First Persistence

### Models (`lib/models/`)
- `ServiceCategory` — ID, title, subtitle, icon key, color accent.
- `GovService` — ID, title, shortTitle, issuingAuthority, categoryId, description, processingTime, feeRange, validity, portalName, scenarios, tags.
- `ServiceScenario` — ID, title, summary, mode (`Online` / `Offline` / `Hybrid`), feeNote, timelineNote, requirements (`List<DocumentItem>`), nextSteps (`List<NextStep>`), commonMistakes (`List<String>`).
- `DocumentItem` — ID, masterDocId (optional link to Wallet), title, subtitle, requirementLevel (`mandatory` / `optional` / `conditional`), format (`Original`, `Photocopy`, `Self-Attested`, `Digital PDF`), acceptedAlternatives, validityNote, tip.
- `NextStep` — stepNumber, title, description, locationOrPortal, estimatedTime, mode, tip.
- `ChecklistProgress` — compositeKey (`serviceId::scenarioId`), serviceId, scenarioId, status (`inProgress` / `ready` / `submitted`), checkedDocIds, docNotes, createdAt, updatedAt.
- `WalletDocument` — masterDocId, title, category, description, status (`have` / `needsRenewal` / `missing`), note, updatedAt.
- `GuideArticle` & `HelplineEntry` & `FaqItem` — structured offline guidance content.
- `AppSettings` — themeMode, textScale, simpleMode, highContrast.

### Persistence Approach
- **100% Local**: Static service/guidance catalog compiled into Dart (`lib/core/data/`).
- **Storage Engine**: `shared_preferences` storing versioned JSON payloads (`dart:convert`):
  - `docura_checklists_v1`
  - `docura_wallet_v1`
  - `docura_bookmarks_v1`
  - `docura_settings_v1`
- **Privacy Guarantee**: Docura never collects, transmits, or stores actual Aadhaar, PAN, Passport, or bank account numbers. Only document readiness status and optional user reminders/notes are saved on-device.

---

## 4. Theme & Accessibility

- **Design System**: Material 3 (`useMaterial3: true`), civic teal primary (`#0B5D6B`), warm saffron accent (`#D96B27`), verified emerald green (`#1E7F4E`), calm neutral surfaces.
- **Modes**: Light, Dark, and System default.
- **Accessibility**:
  - Configurable text scaling (`1.0x`, `1.15x`, `1.3x`) for senior citizens and low-vision users.
  - High-contrast card borders toggle.
  - Plain-language **Simple Mode** helper hints.
  - Minimum `48dp` interactive touch targets, clear semantic labels, icon + text status indicators (never color-only).

---

## 5. Folder Structure (`Source-Code/lib/`)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants.dart
│   ├── enums.dart
│   └── data/
│       ├── guidance_data.dart
│       ├── identity_services.dart
│       ├── master_documents.dart
│       ├── service_catalog.dart
│       └── welfare_services.dart
├── models/
│   ├── app_settings.dart
│   ├── checklist_progress.dart
│   ├── document_item.dart
│   ├── gov_service.dart
│   ├── guide_article.dart
│   ├── next_step.dart
│   ├── service_category.dart
│   ├── service_scenario.dart
│   └── wallet_document.dart
├── providers/
│   └── docura_controller.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── checklist_detail_screen.dart
│   ├── checklists_screen.dart
│   ├── dashboard_screen.dart
│   ├── document_wallet_screen.dart
│   ├── guide_article_screen.dart
│   ├── guide_screen.dart
│   ├── next_steps_screen.dart
│   ├── search_screen.dart
│   ├── service_detail_screen.dart
│   ├── services_screen.dart
│   └── settings_screen.dart
├── services/
│   └── storage_service.dart
├── theme/
│   ├── app_colors.dart
│   ├── app_theme.dart
│   └── app_typography.dart
├── utils/
│   ├── export_formatter.dart
│   ├── formatters.dart
│   └── readiness_utils.dart
└── widgets/
    ├── checklist_summary_card.dart
    ├── document_detail_sheet.dart
    ├── document_tile.dart
    ├── empty_state.dart
    ├── export_sheet.dart
    ├── privacy_banner.dart
    ├── progress_ring.dart
    ├── section_header.dart
    ├── service_card.dart
    ├── status_badge.dart
    └── step_timeline.dart
```

---

## 6. Staged Development Roadmap (40-Commit Progression)

| Stage | Focus | Deliverables |
| --- | --- | --- |
| **Stage 1** | Planning & Foundation | Implementation plan, repo hygiene, Docura package rebrand, domain specs, Material 3 civic theme |
| **Stage 2** | Core Models & Utilities | Constants, enums, typed models, readiness calculator, export formatter |
| **Stage 3** | Offline Data Catalog | Master docs dictionary, 12 Indian government services (28+ scenarios), search index, guides & helplines |
| **Stage 4** | Storage, State & Components | SharedPreferences repository, ChangeNotifier controller, reusable accessible widgets |
| **Stage 5** | Screens & Flows | Home, Services, Service Detail, Interactive Checklist, Document Sheet, Next Steps, Saved Checklists, Wallet, Guide, Search |
| **Stage 6** | Accessibility & Integration | Settings (theme/font/contrast/simple mode), App shell wiring, Export summary sheet, reset flows |
| **Stage 7** | Testing & Documentation | Unit tests, catalog integrity tests, controller tests, widget tests, README & CHANGELOG |

---

## 7. Verification Strategy

- `flutter analyze` — zero errors, zero warnings.
- `flutter test` — unit tests for models/readiness/export, catalog integrity tests, controller persistence tests, and widget tests for key screens and navigation.
- Manual sanity review of offline behavior, dark/light themes, large font scaling, and privacy disclaimer.

---

## 8. Risks & Open Questions

- **Rule & Fee Changes**: Indian government fees, forms, and portals vary by state and may update over time. *Mitigation*: Clearly display disclaimer that checklists are indicative offline guidance and advise confirming at the official portal before submission.
- **No Sensitive Data Entry**: Citizens might expect to upload scans or type ID numbers. *Mitigation*: Keep Docura strictly a lightweight, privacy-safe readiness checklist (no document scans or ID numbers stored).
- **State-Specific Variations**: Income, Caste, Domicile, and Ration Card workflows vary slightly across states. *Mitigation*: Include common baseline requirements with practical state-variation notes.
