# Phase 5 — UI/UX Design System (DOCURA)

Docura's design system uses **Material 3** with calm civic tones, clear hierarchy, high readability, and accessible defaults suitable for Indian citizens across ages, devices, and lighting conditions.

**Source of Truth:**
- `Source-Code/lib/theme/app_colors.dart` — Civic palette & semantic colours
- `Source-Code/lib/theme/app_typography.dart` — Readable Material 3 text scale
- `Source-Code/lib/theme/app_spacing.dart` — Spacing, radii, touch targets & breakpoints
- `Source-Code/lib/theme/app_theme.dart` — Light, Dark & High-Contrast `ThemeData`
- `Source-Code/lib/widgets/responsive_container.dart` — Responsive max-width wrapper

---

## 1. Accessible Colour Palette

### Brand & Semantic Colours
| Token | Hex | Role | Accessibility Note |
| --- | --- | --- | --- |
| `AppColors.primary` | `#0B5D6B` | Primary actions, active nav, civic brand | High contrast on white (`> 7:1`) |
| `AppColors.primaryDark` | `#5BC0CE` | Primary accent in dark mode | Crisp readability on `#0E1518` |
| `AppColors.saffron` | `#D96B27` | Warm accent, hints, in-progress state | Always paired with icon/text |
| `AppColors.verified` | `#1E7F4E` | Ready state, offline badge, wallet match | Paired with check/wallet icons |
| `AppColors.warning` | `#B4690E` | Conditional proofs, renewal reminders | Paired with warning/calendar icons |
| `AppColors.danger` | `#B42318` | Mandatory badge, destructive reset actions | Paired with explicit text labels |
| `AppColors.info` | `#1D5D9B` | Optional badge, official guidance notices | Paired with info icon |

### Neutral Surfaces (Light & Dark)
| Role | Light Mode | Dark Mode |
| --- | --- | --- |
| Background | `#F5F7F9` | `#0E1518` |
| Surface (Card) | `#FFFFFF` | `#162126` |
| Surface Alt | `#EDF2F4` | `#1D2C32` |
| Border (Default) | `#D5E0E4` (`1.0 dp`) | `#2C414A` (`1.0 dp`) |
| Border (High Contrast) | `#10242A` (`1.5 dp`) | `#EAF2F4` (`1.5 dp`) |
| Text Primary | `#10242A` | `#EAF2F4` |
| Text Secondary | `#4A626A` | `#A2B8BF` |

### Category Accents
- **Identity & Tax:** `#0B5D6B` (`Icons.badge_outlined`)
- **Travel & Mobility:** `#1D5D9B` (`Icons.flight_takeoff_outlined`)
- **Civic & Voting:** `#6A4C93` (`Icons.how_to_vote_outlined`)
- **Certificates:** `#B4690E` (`Icons.workspace_premium_outlined`)
- **Welfare & Health:** `#1E7F4E` (`Icons.health_and_safety_outlined`)

---

## 2. Readable Typography Scale (`AppTypography`)

| Style | Size | Weight | Line Height | Usage |
| --- | :---: | :---: | :---: | --- |
| `headlineLarge` | `28 sp` | `800` | `1.20` | Hero titles |
| `headlineMedium` | `24 sp` | `800` | `1.25` | Top-level screen headers |
| `headlineSmall` | `20 sp` | `700` | `1.25` | Sheet & detail card headings |
| `titleLarge` | `18 sp` | `700` | `1.30` | Section headers |
| `titleMedium` | `16 sp` | `600` | `1.35` | Service & checklist item titles |
| `titleSmall` | `14 sp` | `600` | `1.35` | Compact card titles & labels |
| `bodyLarge` | `15 sp` | `400` | `1.45` | Reading paragraphs, tips |
| `bodyMedium` | `14 sp` | `400` | `1.45` | Card descriptions & subtitles |
| `bodySmall` | `12.5 sp` | `400` | `1.40` | Hints, metadata, disclaimers |
| `labelLarge` | `14 sp` | `600` | — | Buttons |
| `labelMedium` | `12 sp` | `600` | — | Badges, chips, nav labels |
| `labelSmall` | `11 sp` | `600` | — | Micro-labels (e.g., Time, Fee) |

**Dynamic Text Scaling:** Users can choose `Normal (1.0×)`, `Large (1.15×)`, or `Extra Large (1.3×)` in **Settings & Accessibility**, applied globally through `MediaQuery.textScaler`.

---

## 3. Spacing, Shape & Responsive Layout (`AppSpacing`)

- **4 dp Grid:** `4`, `8`, `12`, `16`, `20`, `24`, `32 dp`
- **Screen Padding:** `18 dp` (compact phones `< 600 dp`), `24 dp` (medium `600–959 dp`), `32 dp` (expanded `≥ 960 dp`)
- **Max Content Width:** `840 dp` via `ResponsiveContainer` (prevents overly wide lines on tablets/web)
- **Corner Radii:** Badges `8`, Chips `12`, Controls/Inputs `14`, Cards `18`, Hero Banner `22`
- **Elevation:** Flat bordered cards (`elevation: 0`) for clean civic clarity and reliable dark-mode contrast
- **Minimum Touch Target:** `48×48 dp` across buttons, checkboxes, and action targets

---

## 4. Reusable Component Library (`lib/widgets/`)

| Component | Purpose | Key Design Details |
| --- | --- | --- |
| `StatusBadge` | Requirement, format, mode & wallet tags | Auto-brightens foreground in dark mode; icon + text |
| `ProgressRing` | Visual checklist & wallet readiness | Custom painter arc with `Semantics` label |
| `ServiceCard` | Directory & Home popular service card | Category accent icon box, bookmark toggle, compact mode |
| `DocumentTile` | Interactive checklist row | `48 dp` checkbox, strikethrough when ready, notes & Simple Mode hint |
| `DocumentDetailSheet` | Bottom sheet for alternatives & notes | Keyboard-safe inset, accepted proofs, validity alert, save note |
| `ChecklistSummaryCard` | Saved checklist overview card | Ring + status badge + relative time + optional delete |
| `StepTimeline` | Ordered next-steps guide | Connected vertical timeline with mode, duration, portal & tip |
| `PrivacyBanner` | Calm callout for privacy/wallet/disclaimer | Soft tinted fill with icon & clear title |
| `SectionHeader` | Consistent section title + optional action | Pairs `titleLarge` with trailing `TextButton` |
| `EmptyState` | Friendly zero-result / empty-list feedback | Circular icon badge + clear next action button |
| `ExportSheet` | Plain-text summary preview & copy sheet | Monospace selectable preview + one-tap clipboard copy |
| `ResponsiveContainer` | Tablet/web width constraint helper | Centers content cleanly at `≤ 840 dp` |

---

## 5. Iconography & Navigation System

- **Icon Style:** Rounded / Outlined Material icons (`Icons.*_outlined` inactive, `Icons.*_rounded` active) for warm, clear visual differentiation.
- **Primary Navigation:** Persistent 4-tab Material 3 `NavigationBar` (`height: 70 dp`):
  1. **Home** (`home_outlined` / `home_rounded`) — Dashboard, quick search, active resume, wallet stats
  2. **Services** (`explore_outlined` / `explore_rounded`) — Filterable catalog of 12 Indian government services
  3. **Checklists** (`checklist_outlined` / `checklist_rounded`) — Saved applications & Document Wallet link
  4. **Guide** (`menu_book_outlined` / `menu_book_rounded`) — Preparation standards, helplines, FAQs & Settings
- **Secondary Flows:** Standard `MaterialPageRoute` stack with clear `AppBar` back navigation and persistent bottom action bars on `ServiceDetailScreen` and `ChecklistDetailScreen`.
- **Feedback:** Floating rounded `SnackBar` notifications for clipboard copies, sync results, resets, and data clearing.
