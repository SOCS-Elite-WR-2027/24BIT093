# Skillora — Implementation Plan

## 1. Goal

**App name:** Skillora  
**Domain:** Local Community — Community Skill Directory  
**Package ID (planned):** `com.example.skillora`  
**Working folder:** `Source-Code/` (Android + Web targets)

**Problem & Solution:**  
Neighbourhood residents often struggle to coordinate or find reliable information about the skills available locally because there is no centralized directory of residents, abilities, and availability. **Skillora** provides an offline-first shared platform where residents can document their skills, discover neighbours with specific abilities, track community needs and follow-ups, manage directory records as administrators, and retrieve a clear summary of the current community skill directory.

**Expected Outcomes:**
- Maintain an organized community skill directory with persistent offline storage.
- Add, edit, and delete skill records with form validation and confirmation.
- Discover residents based on their skills, neighbourhood zone, and availability.
- Search and filter available skills by keyword, category, availability, status, and sort order.
- Manage directory records via an Administrator console (verify, approve, flag, archive, delete, reset seed data).
- Retrieve a clear, copyable summary of the current community skill directory.

---

## 2. Screens & Navigation

### Bottom Navigation Bar (Material 3 `NavigationBar`)
1. **Summary** — Dashboard overview of total skills, residents, available now, pending reviews, category/zone breakdown, recent additions, and a copyable Directory Summary report.
2. **Directory** — Searchable, filterable list of all skill records with a floating action button to add a new skill record.
3. **Discover** — Resident-first directory to find people by skill, neighbourhood zone, and availability window, with quick follow-up links.
4. **Needs** — Community needs and follow-up tracker where residents post requests, link matching skills, and update resolution status.
5. **Admin** — Administrator management console to review pending records, verify/flag/archive/delete listings, inspect directory health, and manage demo data.

### Secondary Screens & Sheets
- **Skill Detail (`skill_detail_screen.dart`)** — Full skill record, resident contact details, availability, status badge, Edit, and Delete (with confirmation).
- **Add / Edit Skill Form (`skill_form_screen.dart`)** — Validated form for creating or editing a skill record (title, category, proficiency, resident, zone, availability, contact, tags, description).
- **Resident Profile Detail (`resident_detail_screen.dart`)** — All skills offered by a selected resident, contact info, zone, and linked community needs.
- **Directory Summary Report (`directory_report_sheet.dart`)** — Live formatted plain-text summary of the directory with one-tap copy to clipboard.
- **Add / Edit Need Sheet** — Validated form to log a community need, optionally match it to an existing skill record, and record follow-up notes.

---

## 3. Data Model & Offline-First Persistence

### Core Models (`lib/models/`)
| Model | Key Fields |
|---|---|
| `SkillCategory` (enum) | `homeRepair`, `tutoring`, `healthCare`, `techSupport`, `gardening`, `cooking`, `crafts`, `transport`, `other` (with display label & icon mapping) |
| `SkillProficiency` (enum) | `beginner`, `intermediate`, `experienced`, `certified` |
| `RecordStatus` (enum) | `verified`, `pending`, `flagged`, `archived` |
| `SkillRecord` | `id`, `residentId`, `residentName`, `zone`, `title`, `category`, `proficiency`, `description`, `availability`, `contactInfo`, `tags`, `status`, `isAvailable`, `adminNote`, `createdAt`, `updatedAt` |
| `ResidentProfile` | `id`, `name`, `zone`, `contactInfo`, `bio`, `skills` (grouped dynamically from `SkillRecord` list or stored for discovery) |
| `NeedStatus` (enum) | `open`, `matched`, `resolved` |
| `CommunityNeed` | `id`, `title`, `category`, `requestedBy`, `zone`, `description`, `status`, `matchedSkillId`, `followUpNote`, `createdAt`, `updatedAt` |
| `DirectorySummary` | Computed totals: `totalSkills`, `uniqueResidents`, `availableCount`, `verifiedCount`, `pendingCount`, `flaggedCount`, `openNeedsCount`, `resolvedNeedsCount`, `byCategory`, `byZone`, `recentSkills` |

### Persistence Approach
- **Primary storage:** `shared_preferences` storing versioned JSON payloads (`skillora_skills_v1`, `skillora_needs_v1`, `skillora_theme_v1`) behind an abstract `LocalStorage` interface.
- **Why `shared_preferences` + JSON:** Works identically on **Android and Chrome Web** with zero native plugin mismatch or code generation overhead. (A `sqflite`/`drift` adapter can replace `LocalStorage` later if record volume grows into the thousands.)
- **Offline-first seeding:** On first launch (when storage is empty), `seed_data.dart` populates realistic local neighbourhood residents, skills, and sample needs so the app is immediately usable offline.
- **Testing:** An `InMemoryLocalStorage` implementation powers fast, deterministic unit and widget tests.
- **State management:** `DirectoryController` extending `ChangeNotifier` (passed via `ListenableBuilder` / `InheritedNotifier`), keeping dependencies minimal and avoiding blocking login screens.

---

## 4. Theme & File Structure

### Material 3 Theme (`lib/theme/`)
- `useMaterial3: true` with both **light** and **dark** `ThemeData` and a user-selectable theme toggle (`system` / `light` / `dark`).
- Seed palette: Community Teal (`#0F766E`) primary, warm Amber (`#D97706`) secondary for pending/highlight accents, neutral slate surfaces, semantic status colors (verified green, pending amber, flagged coral/red, archived slate).
- Typography: Clean Material 3 type scale with clear hierarchy for headings, metadata chips, and compact mobile cards.

### Folder Structure for `Source-Code/lib/`
```text
Source-Code/lib/
├── main.dart                          # Entry point, storage initialization, runApp
├── app.dart                           # MaterialApp, light/dark ThemeData, root shell
├── theme/
│   ├── app_colors.dart                # Seed palette & semantic status colors
│   ├── app_spacing.dart               # Spacing, radius, and layout constants
│   └── app_theme.dart                 # Material 3 light & dark ThemeData builders
├── models/
│   ├── skill_category.dart            # SkillCategory, SkillProficiency, RecordStatus enums
│   ├── skill_record.dart              # SkillRecord model with JSON (de)serialization
│   ├── resident_profile.dart          # Derived resident discovery model
│   ├── community_need.dart            # NeedStatus enum & CommunityNeed model
│   └── directory_summary.dart         # Aggregated summary stats model
├── data/
│   ├── local_storage.dart             # Storage interface, SharedPreferences & InMemory impls
│   ├── seed_data.dart                 # Realistic sample neighbourhood records
│   └── directory_repository.dart      # CRUD, filtering, grouping & summary persistence layer
├── state/
│   └── directory_controller.dart      # ChangeNotifier coordinating UI state & persistence
├── utils/
│   ├── validators.dart                # Form input validation helpers
│   ├── date_formatters.dart           # Consistent relative/short date formatting
│   └── summary_formatter.dart         # Plain-text Directory Summary report generator
├── widgets/
│   ├── skill_card.dart                # Reusable directory listing card
│   ├── resident_card.dart             # Resident card listing grouped skills
│   ├── need_card.dart                 # Community need card with status & follow-up
│   ├── status_badge.dart              # Verified / Pending / Flagged / Archived badge
│   ├── category_chip_bar.dart         # Horizontal filter chips for categories
│   ├── summary_metric_card.dart       # KPI card for Summary screen
│   ├── category_breakdown_chart.dart  # Horizontal bar breakdown by category / zone
│   └── empty_state_view.dart          # Consistent empty/no-results placeholder
└── screens/
    ├── home_shell.dart                # NavigationBar scaffold & theme toggle app bar
    ├── summary_screen.dart            # Community directory overview dashboard
    ├── directory_screen.dart          # Searchable, filterable skill directory list
    ├── discover_screen.dart           # Resident-centric skill discovery view
    ├── needs_screen.dart              # Community needs & follow-up tracker
    ├── admin_screen.dart              # Admin moderation & directory management console
    ├── skill_detail_screen.dart       # Full skill detail with edit/delete actions
    ├── skill_form_screen.dart         # Add / edit skill record form
    ├── resident_detail_screen.dart    # Resident profile & all offered skills
    └── directory_report_sheet.dart    # Formatted summary report sheet + copy action
```

---

## 5. Milestones & Screenshots

| Milestone | Scope | Verification | Screenshot |
|---|---|---|---|
| **M1 — Shell & Theme** | Scaffold `Source-Code/` Flutter project (`skillora`), Material 3 light/dark theme, 5-tab `NavigationBar` shell, theme toggle, empty screen stubs | `flutter analyze` (0 errors), smoke widget test | `assets/screenshots/01-app-shell.png` |
| **M2 — Data Layer & Seed** | Models (`SkillRecord`, `CommunityNeed`, `ResidentProfile`, `DirectorySummary`), JSON `LocalStorage`, repository, `DirectoryController`, seed data | `flutter analyze`, unit tests for serialization, CRUD & summary math | `assets/screenshots/02-directory-seeded.png` |
| **M3 — Directory CRUD** | Complete `DirectoryScreen` list, `SkillDetailScreen`, validated `SkillFormScreen` (add/edit), delete with confirmation dialog, empty states | `flutter analyze`, widget tests for add/edit/delete flow | `assets/screenshots/03-skill-crud.png` |
| **M4 — Search, Filter & Discover** | Live search bar, category/availability/status filter chips, sort controls, `DiscoverScreen` grouping people by skills, `ResidentDetailScreen` | `flutter analyze`, unit & widget tests for search/filter/sort | `assets/screenshots/04-discover-and-filter.png` |
| **M5 — Community Needs** | `NeedsScreen` with create/edit/delete needs, match to skill record, status workflow (`Open` → `Matched` → `Resolved`), follow-up notes | `flutter analyze`, widget tests for need matching & status updates | `assets/screenshots/05-community-needs.png` |
| **M6 — Admin & Summary Report** | Full `SummaryScreen` KPI cards + category/zone breakdown, `DirectoryReportSheet` (copyable plain-text summary), `AdminScreen` moderation queue (verify/flag/archive/delete/reset demo data) | `flutter analyze`, full `flutter test` suite, release APK/AAB build (when SDK available) | `assets/screenshots/06-summary-and-admin.png` |

> **Target commit workflow:** Each checkpoint uses the repository's two-commit progression workflow via `commit-progression-changelog-builder` (primary change commit + `docs(changelog): record progression for <hash>`). No empty or padded commits.

---

## 6. Verification Strategy

At every milestone:
1. Run `flutter analyze` from `Source-Code/` — must report **0 errors**.
2. Run `flutter test` from `Source-Code/` — all unit and widget tests must pass.
3. Run the app on Chrome (`flutter run -d chrome --web-port=8080`) and capture one real screenshot into `assets/screenshots/NN-short-name.png` (or explicitly note `"screenshot not captured"` if environment tools prevent capture).
4. Review changed files and wait for user confirmation before committing and pushing.

---

## 7. Risks, Environment Findings & Open Questions

### Environment Findings (Checked on This Machine)
- **Missing tools:** `flutter`, `dart`, `java`, and `adb` are **not found** on `PATH` or common install locations (`C:\src\flutter`, `C:\flutter`, `%LOCALAPPDATA%\Android\Sdk`).
- **Python:** Only the Windows Store stub is on `PATH` (`python --version` failed to execute). `update_changelog.py` requires Python, so changelog updates can be performed directly or once Python is installed/added to `PATH`.
- **Present tools:** `git version 2.56.1.windows.2`, `node v26.15.0`.
- **Existing uncommitted change:** `PROMPT.md` currently has a local modification removing Step 1 text (left untouched).
- **Impact:** Until Flutter SDK (and Android SDK/JDK for APK/AAB) is installed and on `PATH`, Steps 3–5 cannot run `flutter create`, `flutter analyze`, `flutter test`, Chrome screenshots, or APK/AAB builds.

### Technical Risks
- **Web vs Android persistence:** Using `shared_preferences` avoids `sqflite` web incompatibility; if multi-device sync is needed later, introduce a backend repository behind `LocalStorage` / `DirectoryRepository`.
- **Admin access without login:** Because this app is offline-first with no required authentication, the **Admin** tab is directly accessible for demonstration and local management. If deployed publicly, add role-based auth and server-side authorization.
- **No fabricated artifacts:** Per `PROMPT.md`, test outputs, screenshots, APK/AAB builds, and keylogger reports will only be recorded when genuinely produced.

### Open Questions for Approval
1. Are the **5 bottom nav tabs** (`Summary`, `Directory`, `Discover`, `Needs`, `Admin`) approved, or would you prefer combining `Needs` into `Discover` for a 4-tab bar?
2. Should the **Admin** tab be open directly (offline demo style) or guarded by an optional local Admin Mode toggle / PIN?
3. Do you want to install/locate the **Flutter SDK** before starting Step 3 (`flutter create`), or should we write the Dart source skeleton directly first?
4. Do you want to keep or revert the existing uncommitted edit in `PROMPT.md`?
