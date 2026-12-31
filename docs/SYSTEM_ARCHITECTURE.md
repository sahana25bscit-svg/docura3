# Phase 4 — System Architecture (DOCURA)

Docura follows a **modular, layered, offline-first architecture** that cleanly separates presentation, business logic, domain models, bundled government service data, and local persistence.

---

## 1. Layered Architecture Overview

```mermaid
flowchart TB
    subgraph UI["Presentation Layer (lib/screens, lib/widgets, lib/theme, lib/routes)"]
        S1["Home / Services / Checklists / Guide"]
        S2["Detail / Checklist / Next Steps / Wallet / Search / Settings"]
        W["Reusable Components + Design Tokens"]
        R["AppRoutes Navigation Helper"]
    end

    subgraph Logic["Business Logic & State Layer (lib/providers, lib/utils)"]
        C["DocuraController (ChangeNotifier)"]
        U["ReadinessUtils / ExportFormatter / AppFormatters"]
    end

    subgraph Domain["Domain Models Layer (lib/models, lib/core/enums.dart)"]
        M["GovService, ServiceScenario, DocumentItem, NextStep"]
        P["ChecklistProgress, WalletEntry, AppSettings, GuideArticle"]
    end

    subgraph Data["Data & Persistence Layer (lib/core/data, lib/services)"]
        CAT["Static ServiceCatalog & GuidanceData (Offline Compiled)"]
        IF["DocuraStorage (Abstract Interface)"]
        SP["SharedPrefsStorageService (JSON v1)"]
        MEM["InMemoryDocuraStorage (Tests)"]
    end

    UI --> Logic
    UI --> Domain
    UI --> CAT
    Logic --> Domain
    Logic --> CAT
    Logic --> IF
    SP -.implements.-> IF
    MEM -.implements.-> IF
```

---

## 2. Responsibility of Each Layer

| Layer | Folder(s) | Responsibilities | Must NOT Do |
| --- | --- | --- | --- |
| **Presentation** | `lib/screens/`, `lib/widgets/`, `lib/routes/` | Render UI, handle user gestures, apply responsive layout and accessibility semantics, push/pop routes. | Direct `SharedPreferences` calls, JSON parsing, or hardcoded service arrays. |
| **Design System** | `lib/theme/` | Define colour palette, typography scale, spacing/radius tokens, breakpoints, and Material 3 light/dark themes. | Feature-specific business rules or persistence. |
| **State & Business Logic** | `lib/providers/`, `lib/utils/` | Manage checklists, wallet statuses, bookmarks, settings; compute mandatory/overall readiness; format plain-text exports. | Import platform-specific storage directly (uses `DocuraStorage` interface). |
| **Domain Models** | `lib/models/`, `lib/core/enums.dart` | Provide immutable typed entities with `copyWith()`, `toJson()`, `fromJson()`, and derived helpers (`isMandatory`, `key`). | Hold UI widgets or mutable global state. |
| **Service Information** | `lib/core/data/` | Supply curated offline Indian government service checklists, scenarios, master proofs, guides, helplines, and search index. | Mutate user state or perform network fetches. |
| **Local Storage** | `lib/services/` | Persist and load versioned JSON payloads with safe error recovery on corrupt/missing data. | Contain UI logic or service catalog rules. |

---

## 3. Unidirectional Data Flow

```mermaid
sequenceDiagram
    participant U as Citizen (UI)
    participant S as ChecklistDetailScreen
    participant C as DocuraController
    participant R as ReadinessUtils
    participant D as DocuraStorage

    U->>S: Taps checkbox on "Proof of Address"
    S->>C: toggleDocumentChecked(service, scenario, docId)
    C->>R: deriveStatus(updatedProgress, scenario)
    R-->>C: ChecklistStatus.ready / inProgress
    C->>C: Update immutable map & notifyListeners()
    C-->>S: ListenableBuilder rebuilds UI immediately
    C->>D: saveChecklists(serializedJson)
```

---

## 4. Local Storage Schema (Versioned & Offline-First)

| Storage Key | Payload Structure | Recovery Strategy |
| --- | --- | --- |
| `docura_checklists_v1` | JSON object keyed by `serviceId::scenarioId` → `ChecklistProgress` | Returns `{}` if missing or malformed JSON |
| `docura_wallet_v1` | JSON object keyed by `masterDocId` → `WalletEntry` | Returns `{}` if missing or malformed JSON |
| `docura_bookmarks_v1` | `List<String>` of bookmarked `serviceId` values | Returns empty `Set` if missing |
| `docura_settings_v1` | JSON object → `AppSettings` (`themePreference`, `textScale`, `simpleMode`, `highContrast`) | Falls back to safe defaults; clamps `textScale` (`0.9–1.4`) |

---

## 5. Offline-First & Scalability Design

### Zero-Network Operation
- Every government service checklist, accepted alternative, step-by-step guide, rejection tip, helpline, and FAQ is compiled directly into Dart `const` structures under `lib/core/data/`.
- No internet check, retry queue, or login gate exists anywhere in the critical path.

### Adding a New Government Service (Scalability Recipe)
1. Append a `GovService` entry (with 1–4 `ServiceScenario` definitions) in `lib/core/data/identity_services.dart`, `welfare_services.dart`, or a new domain file.
2. Link reusable proofs via `masterDocId` (referencing `kMasterDocuments`) to unlock automatic Document Wallet matching.
3. Add the list to `ServiceCatalog.services` in `lib/core/data/service_catalog.dart`.
4. Run `flutter test` — `catalog_test.dart` automatically validates unique IDs, valid category links, valid `masterDocId` references, non-empty formats, and presence of next steps.

### Swapping Storage Backend in the Future
- Because `DocuraController` depends only on `DocuraStorage`, migrating from `SharedPreferences` to SQLite/Drift or encrypted file storage requires writing only a new class implementing `DocuraStorage` and passing it from `DocuraApp`.

### Testability Strategy
- **Pure Unit Tests:** Models (`toJson`/`fromJson`), `ReadinessUtils`, `ExportFormatter`, `AppFormatters`.
- **Integrity Tests:** `ServiceCatalog` & `GuidanceData` schema validation.
- **Controller Tests:** `DocuraController` driven by `InMemoryDocuraStorage`.
- **Widget Tests:** Full user journeys across bottom navigation, scenario selection, checklist creation, and accessibility settings.
