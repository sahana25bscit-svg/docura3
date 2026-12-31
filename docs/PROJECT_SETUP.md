# Phase 3 — Project Setup (Flutter & Dart)

> **Project Root:** `Source-Code/`  
> **Package Name:** `docura`  
> **Android Application ID:** `com.example.docura`  
> **Version:** `1.0.0+1`  
> **Flutter SDK:** `3.50.4` (stable) · **Dart SDK:** `3.14.4`

---

## 1. Environment & Platform Support

| Item | Configuration |
| --- | --- |
| **Primary Platform** | Android (Kotlin `MainActivity`, Gradle KTS, Java 17 target) |
| **Preview Platform** | Web (responsive preview, `manifest.json`, `index.html`) |
| **Dart SDK Constraint** | `^3.14.3` |
| **Material Design** | `useMaterial3: true` with `uses-material-design: true` |
| **Offline Mode** | All assets & catalogs compiled directly into the app bundle |

---

## 2. Dependencies (`Source-Code/pubspec.yaml`)

### Runtime Dependencies (Minimal & Offline-Safe)
| Package | Version | Purpose |
| --- | --- | --- |
| `flutter` (SDK) | bundled | Core UI framework |
| `material_ui` | `^1.14.0` | Material 3 widgets & theming components |
| `shared_preferences` | `^2.5.3` | Local key-value persistence for JSON payloads |

### Development Dependencies
| Package | Version | Purpose |
| --- | --- | --- |
| `flutter_test` (SDK) | bundled | Unit, catalog, controller & widget tests |
| `flutter_lints` | `^6.0.0` | Recommended Dart & Flutter static analysis rules |
| `flutter_launcher_icons` | `^0.14.3` | Optional Android launcher icon generator |

> **Why minimal dependencies?** Keeping the dependency tree small improves Android APK size, reduces supply-chain risk, eliminates runtime network requirements, and speeds up builds and upgrades.

---

## 3. Application Configuration Checklist

- **Package & Identity:**
  - `pubspec.yaml`: `name: docura`, description set for Indian government document checklists.
  - `android/app/build.gradle.kts`: `namespace = "com.example.docura"`, `applicationId = "com.example.docura"`, Java 17 compatibility.
  - `android/app/src/main/AndroidManifest.xml`: `android:label="Docura"`.
  - `android/app/src/main/kotlin/com/example/docura/MainActivity.kt`: Clean Kotlin entry activity.
- **Web Preview Metadata:**
  - `web/index.html` & `web/manifest.json`: Branded as `Docura`, civic teal theme color `#0B5D6B`.
- **Static Analysis:**
  - `analysis_options.yaml`: Enables `package:flutter_lints/flutter.yaml` plus targeted maintainability rules (`prefer_const_constructors`, `prefer_final_locals`, `avoid_print`, `use_super_parameters`).
- **Repository Hygiene:**
  - `.gitignore` excludes `local.properties`, keystores, `.apk`/`.aab` binaries, build artifacts, and local keylogger logs.

---

## 4. Maintainable Folder Structure (`Source-Code/`)

```text
Source-Code/
├── android/                     # Android Gradle KTS project & Kotlin host
├── web/                         # Web preview shell & PWA manifest
├── lib/
│   ├── main.dart                # Binding initialization & app bootstrap
│   ├── app.dart                 # Root DocuraApp shell, ThemeMode, TextScaler & NavigationBar
│   ├── core/
│   │   ├── constants.dart       # App metadata, storage keys, scale presets & disclaimers
│   │   ├── enums.dart           # Strongly typed requirement, format, mode & status enums
│   │   └── data/                # Compiled offline Indian government services & guides
│   │       ├── guidance_data.dart
│   │       ├── identity_services.dart
│   │       ├── master_documents.dart
│   │       ├── service_catalog.dart
│   │       └── welfare_services.dart
│   ├── models/                  # Immutable domain models & JSON serialization
│   ├── providers/               # ChangeNotifier state controller (DocuraController)
│   ├── routes/                  # Centralized navigation helpers (AppRoutes)
│   ├── screens/                 # Feature screens (Home, Services, Detail, Checklist, Wallet, Guide, Search, Settings)
│   ├── services/                # Storage interface + SharedPreferences implementation
│   ├── theme/                   # Design system tokens, palette, typography, spacing & themes
│   ├── utils/                   # Pure business helpers (readiness, export, date formatting)
│   └── widgets/                 # Reusable, accessible UI components & responsive wrappers
├── test/
│   ├── catalog_test.dart        # Catalog schema & search index integrity tests
│   ├── controller_test.dart     # State persistence & wallet auto-sync tests
│   ├── models_and_utils_test.dart # Serialization, readiness & export tests
│   └── widget_test.dart         # Navigation, scenario & settings UI flow tests
├── analysis_options.yaml        # Static analysis configuration
└── pubspec.yaml                 # Project manifest & dependencies
```

---

## 5. Flutter Best Practices Applied

1. **Immutable Data Models:** `const` constructors, typed fields, `copyWith()`, and safe JSON parsing with fallbacks.
2. **Dependency Inversion for Storage:** `DocuraController` depends on the `DocuraStorage` abstract interface, making unit testing fast and deterministic with `InMemoryDocuraStorage`.
3. **Zero Third-Party Bloat:** Built-in `ChangeNotifier` + `ListenableBuilder` covers the app's reactive state cleanly without unnecessary packages.
4. **Deferred Lifecycle Writes:** Side-effects like creating a checklist on open are deferred with `addPostFrameCallback` to prevent mid-frame rebuild errors.
5. **Versioned Local Keys:** All storage keys carry a `_v1` suffix (`docura_checklists_v1`, `docura_wallet_v1`, `docura_bookmarks_v1`, `docura_settings_v1`) to support future schema migrations safely.
6. **Continuous Verification:** Every phase is checked with `flutter analyze` and `flutter test`.

---

## 6. Local Setup & Verification Commands

```powershell
cd Source-Code
flutter pub get          # Install dependencies
flutter analyze          # Must report: No issues found!
flutter test             # Run unit, catalog, controller & widget tests
flutter run              # Run on Android device or emulator
flutter run -d chrome    # Preview on web
flutter build apk --release   # Build Android APK
```
