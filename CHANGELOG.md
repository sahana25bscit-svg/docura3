# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [v1.0.0-final] - 2026-12-31 15:40:00 IST

- **Progression**: `4cd972f` --> `Phases 16–20` --> `Phases 21–23` --> `Phases 24–25 (Final Release)`
- **Previous Milestone Hash**: `4cd972f`
- **Timestamp (IST)**: `2026-12-31 15:40:00 IST`
- **Milestone**: `Phases 16–25 — Personal Notes, Offline Persistence, Glossary, Verified India/TN Sources, Privacy, Accessibility, Optimization, Tests & Final Release APK`

### Progression Summary
Added checklist-level personal preparation notes with local `PrivacyGuard` warnings (Aadhaar/PAN/OTP/password detection, strictly on-device), included them in plain-text exports, and verified cold-restart offline persistence via `SharedPreferences.setMockInitialValues`.
Verified authoritative Indian and Tamil Nadu government portals on `31 Dec 2026` (updated Aadhaar update fee to `₹75`, added TN e-Sevai `REV-101/102/103` & Legal Heir references, documented in `docs/GOVERNMENT_SOURCES.md`), added searchable 16-term `GlossaryScreen`, and added `PrivacyTransparencyScreen` with independent-app disclaimer and zero-permissions audit.
Refined accessibility and responsiveness (`ResponsiveContainer` across Guide/Article/Settings, removed raw `serviceId` leak in orphan delete dialog, crisp `600ms` splash delay, graceful storage error fallback in `DocuraController`, verified `1.3×` Extra Large text scale).
Verified `flutter analyze` (**0 issues**), `flutter test` (**36/36 passed**), and `flutter build apk --release` (**49.3 MB** / `51,701,759 bytes`, icon font tree-shaken **99.1%**, kept gitignored in `apk/docura-1.0.0.apk`).

### Keylogger Report
Local keylogger log files exist in `setup/keylogger/Windows/logs/` and are ignored by Git.
In accordance with repository privacy rules, keylogger log contents were not read or committed.

---

## [2e3d8a9] - 2026-12-31 13:30:00 IST

- **Progression**: `14b7626` --> `3f061bd` --> `699f6d2` --> `2e3d8a9`
- **Previous Commit Hash**: `14b7626`
- **New Commit Hash**: `2e3d8a9`
- **Timestamp (IST)**: `2026-12-31 13:30:00 IST`
- **Milestone**: `Phases 11–15 — Service Details, Scenario Types, Checklist Filters, Saved Management & Readiness Tracking`

### Progression Summary
Upgraded `ServiceDetailScreen` with explicit **Eligibility**, **Application Modes**, copyable **Official Portal Links**, and a **Verification Required** notice flagging indicative fees/timelines/rules.
Added `ScenarioType` (`New Application`, `Correction`, `Renewal`, `Replacement`) with filter chips, expanding the catalogue to **14 services / 28 scenarios** (added Aadhaar PVC Replacement and Voter ID Lost/Damaged EPIC Replacement).
Split interactive checklist filters into **All**, **Mandatory**, **Conditional**, **Optional**, **Missing**, and **Ready** with live item counts, plus mandatory readiness progress bars on both detail and summary cards.
Added saved checklist renaming (`customTitle`), `ServiceCatalog.resolveTarget` canonical identifier lookup, safe orphan fallback cards with removal, and mandatory-based **All**, **In Progress**, and **Ready** saved checklist filters.
Verified `flutter analyze` with **0 issues** and `flutter test` with **28/28 tests passing**.

### Keylogger Report
Local keylogger log files exist in `setup/keylogger/Windows/logs/` and are ignored by Git.
In accordance with repository privacy rules, keylogger log contents were not read or committed.

---

## [18739fc] - 2026-12-31 13:10:00 IST

- **Progression**: `a938440` --> `000509a` --> `b773785` --> `4e8d2c9` --> `4619c65` --> `18739fc`
- **Previous Commit Hash**: `a938440`
- **New Commit Hash**: `18739fc`
- **Timestamp (IST)**: `2026-12-31 13:10:00 IST`
- **Milestone**: `Phases 6–10 — Splash, Onboarding, Home Dashboard, Navigation, Expanded Catalogue & Search/Filters`

### Progression Summary
Added `SplashScreen` and 3-step `OnboardingScreen` explaining Docura's purpose, scenario-based checklists, and progress tracking, with completion saved locally (`docura_onboarding_v1`).
Upgraded `DashboardScreen` with interactive Service Categories, Popular Services, Saved Checklist access, and Document Preparation Guidance, wrapped in `ResponsiveContainer`.
Updated bottom navigation labels to **Home**, **Explore**, **My Checklists**, and **Guide & Info**, preserving state via `IndexedStack` and returning to Home on system back via `PopScope`.
Expanded the catalogue to **14 services / 26 scenarios** (renaming **Community / Caste Certificate** and adding **Nativity Certificate** and **Legal Heir Certificate**), plus persisted recent searches (`docura_recent_searches_v1`), category/application-mode/saved filters, reset controls, responsive 2-column grid, and `StatusBadge` ellipsis safety.
Verified `flutter analyze` with **0 issues** and `flutter test` with **22/22 tests passing**.

### Keylogger Report
Local keylogger log files exist in `setup/keylogger/Windows/logs/` and are ignored by Git.
In accordance with repository privacy rules, keylogger log contents were not read or committed.

---

## [7115c2f] - 2026-12-31 12:51:00 IST

- **Progression**: `d9e7d12` --> `8362130` --> `37ce184` --> `1e7bba6` --> `7115c2f`
- **Previous Milestone Hash**: `d9e7d12`
- **New Commit Hash**: `7115c2f`
- **Timestamp (IST)**: `2026-12-31 12:51:00 IST`
- **Milestone**: `Phases 2–5 — Requirement Analysis, Project Setup, System Architecture & UI/UX Design System`

### Progression Summary
Added comprehensive planning and engineering documentation for Phase 2 (`docs/REQUIREMENT_ANALYSIS.md`), Phase 3 (`docs/PROJECT_SETUP.md`), Phase 4 (`docs/SYSTEM_ARCHITECTURE.md`), and Phase 5 (`docs/DESIGN_SYSTEM.md`).
Tightened `Source-Code/analysis_options.yaml` with `prefer_const_constructors`, `prefer_const_declarations`, `prefer_final_locals`, `use_super_parameters`, `avoid_print`, and `prefer_initializing_formals`, fixing two const lint hints.
Implemented `AppSpacing` design tokens and `ResponsiveContainer` layout wrapper, integrated them into `AppTheme`, and added `design_system_test.dart`.
Verified `flutter analyze` with **0 issues** and `flutter test` with **18/18 tests passing**.

### Keylogger Report
Local keylogger log files exist in `setup/keylogger/Windows/logs/` and are ignored by Git.
In accordance with repository privacy rules, keylogger log contents were not read or committed.

---

## [v1.0.0] - 2026-12-31 11:46:00 IST

- **Progression**: `a95a8d8` --> `d0159a5` --> `v1.0.0 (40 commits total)`
- **Baseline Commit Hash**: `a95a8d8`
- **Previous Commit Hash**: `d0159a5`
- **Timestamp (IST)**: `2026-12-31 11:46:00 IST`
- **Milestone**: `Docura v1.0.0 — Offline-first Indian government services document checklist app`

### Progression Summary
Delivered Docura across 40 focused, meaningful commits covering Stage 1 planning and project understanding, Material 3 civic light/dark theming, typed domain models, offline Indian government services catalog (12 services, 22 scenarios, 14 master wallet documents), SharedPreferences persistence, ChangeNotifier state management, 11 screens/flows, export summary sheet, and accessibility settings.
Verified `flutter analyze` with **0 issues** and `flutter test` with **15/15 tests passing** (unit, catalog integrity, controller persistence, and widget flows).
Updated README and project docs, removed template rainwater stubs, and ignored local keylogger logs and release binaries.

### Stage Breakdown
- **Stage 1 — Planning & Foundation (`1e9adcf`..`3633629`):** Implementation plan, repo hygiene, Docura package rebrand (`com.example.docura`), domain requirements, taxonomy spec, and civic Material 3 light/dark themes.
- **Stage 2 — Models & Utilities (`3a9db69`..`138ee53`):** Constants, enums, typed models, readiness calculator, plain-text export formatter, and date helpers.
- **Stage 3 — Offline Data Catalog (`b41f0b1`..`c449a65`):** Master document dictionary, 12 Indian government services (Aadhaar, PAN, Passport, DL, Voter ID, Ration Card, Income, Caste, Domicile, Birth, Marriage, Ayushman Bharat), offline search index, guides, helplines, and FAQs.
- **Stage 4 — Storage, State & Components (`0f39986`..`fd9d74e`):** `SharedPreferences` JSON storage, `DocuraController`, reusable status badges, progress ring, privacy banners, service card, document tile, and step timeline.
- **Stage 5 — Screens & User Flows (`b14423d`..`3280815`):** Home dashboard, filterable Services directory, Service Detail scenario selector, interactive Checklist screen, Document Detail sheet with notes, Next Steps guide, Saved Checklists hub, Document Wallet, Guide hub/articles, and Unified Search.
- **Stage 6 — Accessibility & Shell (`67444b4`..`033b88a`):** Settings (theme mode, text scaling, Simple Mode, High-Contrast borders), app shell routing, template cleanup, and Export Summary bottom sheet.
- **Stage 7 — Lint Fixes, Tests & Docs (`9b19d84`..`d0159a5`):** Initializing-formal lint fixes, `pubspec.lock` sync, unit/catalog/controller/widget test suites, `ChecklistDetailScreen.initState` lifecycle fix, and updated `README.md`.

### Keylogger Report
Local keylogger log files exist in `setup/keylogger/Windows/logs/` and are ignored by Git.
In accordance with repository privacy rules, keylogger log contents were not read or committed.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
