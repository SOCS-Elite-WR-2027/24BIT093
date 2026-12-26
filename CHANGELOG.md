# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [47e0636] - 2026-12-26 11:05:47 IST

- **Progression**: `141c947` --> `7c31555` --> `47e0636`
- **Old Commit Hash**: `141c947`
- **New Commit Hash**: `47e0636`
- **Timestamp (IST)**: `2026-12-26 11:05:47 IST`
- **Commit Message**: `docs(readme): document Skillora app overview, features, users, and architecture`

### Progression Summary
Expanded the root README.md from a two-line student header into a full Skillora project overview.
Added the application name, Android application ID (`com.example.skillora`), feature list, target end users, and technical flow for both the Flutter app and the React/Express/MySQL web variant.
Included repository layout, quick-start commands, and verification notes drawn from the existing source code.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only Windows Default Lock Screen and Shut Down Windows events from 2026-12-18 and predates this 2026-12-26 session.
No keylogger process is running and no 2026-12-26 session log exists, so no typing activity is attributed to commit 47e0636.

---

## [141c947] - 2026-12-26 10:30:53 IST

- **Progression**: `1b22170` --> `96f80e2` --> `141c947`
- **Old Commit Hash**: `1b22170`
- **New Commit Hash**: `141c947`
- **Timestamp (IST)**: `2026-12-26 10:30:53 IST`
- **Commit Message**: `feat(web): add React, Express, and MySQL Skillora full-stack app`

### Progression Summary
Resumed the abandoned Antigravity full-stack Skillora build by removing the stray `ty` prefix that corrupted Source-Code/frontend/package.json.
Committed the React + Tailwind CSS + Vite frontend, Express REST API (skills, residents, needs, summary/export, reset-demo), MySQL schema/seed plus in-memory fallback store, and npm dev workspace scripts.
Verified the production frontend build and smoke-tested the API endpoints (CRUD, status patch, validation 400s, summary export); documented both web and Flutter apps in Source-Code/README.md and ignored node_modules/dist/.env.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only Windows Default Lock Screen and Shut Down Windows events from 2026-12-18 and predates this 2026-12-26 session.
No keylogger process is running and no 2026-12-26 session log exists, so no typing activity is attributed to commit 141c947.

---

## [1b22170] - 2026-12-26 09:45:00 IST

- **Progression**: `5aa18bc` --> `3d1270b` --> `1b22170`
- **Old Commit Hash**: `5aa18bc`
- **New Commit Hash**: `1b22170`
- **Timestamp (IST)**: `2026-12-26 09:45:00 IST`
- **Commit Message**: `docs(plan): add implementation plan and update PROMPT.md`

### Progression Summary
Added IMPLEMENTATION_PLAN.md (163 lines) capturing Skillora's planned screens, data models, offline-first persistence notes, milestones, and risks.
Committed the user's edits to PROMPT.md setting the app name placeholder to `<skillora 2>` and trimming the Step 1 audit block.
Intentionally left apk/skillora-1.0.0.apk (50.2 MB binary) and the superseded React/Express folders containing node_modules/ untracked.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only lock-screen and shutdown window events from 2026-12-18 and predates this 2026-12-26 session.
No keylogger log from the 2026-12-26 session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 1b22170.

---

## [5aa18bc] - 2026-12-26 07:17:00 IST

- **Progression**: `9e1febe` --> `a7a7fc4` --> `5aa18bc`
- **Old Commit Hash**: `9e1febe`
- **New Commit Hash**: `5aa18bc`
- **Timestamp (IST)**: `2026-12-26 07:17:00 IST`
- **Commit Message**: `feat(firebase): implement full Firebase Auth, Firestore, and Storage Skillora app`

### Progression Summary
Added firebase_core, firebase_auth, cloud_firestore, firebase_storage, image_picker, and intl dependencies plus INTERNET permission and conditional google-services Gradle wiring (minSdk 23).
Implemented complete Firestore models and services for users (with private contact subdocuments), skills (9 categories), community_posts, comments, connection_requests, notifications, and reports, plus FirebaseErrorMapper and ProfileStorageService (5 MB JPG/PNG/WEBP validation).
Built Authentication (Login with Remember Me & Forgot Password, Registration, AuthGate, FirebaseSetupScreen fallback), 5-tab SkilloraShell (Home, Explore, Add Skill, Community, Profile), Member Profiles, Connection Requests, Comments, In-App Notifications, and Admin Moderation Dashboard.
Verified with flutter analyze (0 errors, 0 warnings; async BuildContext hints fixed) and flutter test (6/6 passing); live Firebase runtime and APK release build remain pending until android/app/google-services.json is added.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only lock-screen and shutdown window events from 2026-12-18 and predates this 2026-12-26 session.
No keylogger log from the 2026-12-26 session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 5aa18bc.

---

## [9e1febe] - 2026-12-26 07:01:00 IST

- **Progression**: `7987cf9` --> `aa172a3` --> `9e1febe`
- **Old Commit Hash**: `7987cf9`
- **New Commit Hash**: `9e1febe`
- **Timestamp (IST)**: `2026-12-26 07:01:00 IST`
- **Commit Message**: `feat(ui): polish white-purple responsive UI and add Firebase security rule templates`

### Progression Summary
Upgraded Skillora's Material 3 theme to a clean white background with royal purple accents, consistent TextTheme hierarchy, soft card shadows, and responsive breakpoints (phone NavigationBar + tablet NavigationRail).
Added reusable UI components (AppSurfaceCard, SectionHeader, CategoryPill, AppSearchBar, MemberCard, ResponsiveContainer, ResponsiveCardGrid) and updated all screens to eliminate duplicated dialogs/forms and prevent narrow-screen overflows.
Added ready-to-deploy Firebase security templates (firestore.rules, storage.rules, firestore.indexes.json) covering all 7 planned collections with ownership, privacy, and admin role guards.
Verified with flutter analyze (0 errors, 0 warnings) and flutter test (4/4 passing after fixing AppSurfaceCard Material wrapping and CategoryPill flex constraints).

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only lock-screen and shutdown window events from 2026-12-18 and predates this 2026-12-26 session.
No keylogger log from the 2026-12-26 session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 9e1febe.

---

## [7987cf9] - 2026-12-24 15:31:00 IST

- **Progression**: `6d9b3c6` --> `50fdf5e` --> `7987cf9`
- **Old Commit Hash**: `6d9b3c6`
- **New Commit Hash**: `7987cf9`
- **Timestamp (IST)**: `2026-12-24 15:31:00 IST`
- **Commit Message**: `docs(agents): persist auto-commit and push workflow for future conversations`

### Progression Summary
Added root AGENTS.md documenting the owner's standing instruction to automatically stage, commit, update CHANGELOG.md, and push safe project changes after every prompt across future conversations.
Updated setup/AGENTS.md so it stays aligned with the auto-commit rule while keeping the single-copy setup/ layout for the commit skill and keylogger.
Retained strict exclusions for node_modules/, large .apk/.aab binaries, android/local.properties, *.log files, build outputs, and secrets.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only lock-screen and shutdown window events from 2026-12-18 and predates this 2026-12-24 session.
No keylogger log from the 2026-12-24 session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 7987cf9.

---

## [6d9b3c6] - 2026-12-24 15:29:00 IST

- **Progression**: `06c8138` --> `ae73137` --> `6d9b3c6`
- **Old Commit Hash**: `06c8138`
- **New Commit Hash**: `6d9b3c6`
- **Timestamp (IST)**: `2026-12-24 15:29:00 IST`
- **Commit Message**: `refactor(arch): add services, providers, and utilities layers to Skillora`

### Progression Summary
Added scalable services/ (StorageService, SeedDataService, SummaryService), providers/ (SkilloraProvider), and utilities/ (AppConstants, Validators, Formatters, AppDialogs) folders to Source-Code/skillora/lib/ while preserving existing screens, widgets, models, data, and state code.
Wired SkilloraProvider into lib/main.dart, fixed the analysis_options.yaml lint include (package:flutter_lints/flutter.yaml), updated README.md, and added unit/widget tests for the new layers.
Included Flutter-generated project files (.gitignore, .metadata, android/ Gradle wrapper updates, web/ platform files) and DropdownButtonFormField initialValue updates for Flutter 3.50.3 compatibility.
Verified with flutter analyze (0 errors, 0 warnings), flutter test (4/4 passing), and flutter build web --no-pub.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is still 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It contains only lock-screen and shutdown window events from 2026-12-18 and predates this 2026-12-24 session.
No keylogger log from the 2026-12-24 session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 6d9b3c6.

---

## [06c8138] - 2026-12-22 07:04:30 IST

- **Progression**: `4706e18` --> `06c8138`
- **Old Commit Hash**: `4706e18`
- **New Commit Hash**: `06c8138`
- **Timestamp (IST)**: `2026-12-22 07:04:30 IST`
- **Commit Message**: `feat(flutter): add complete Skillora Android app`

### Progression Summary
Added the complete Skillora Community Skill Directory Flutter & Dart Android project under Source-Code/skillora/ (39 files, 4,262 insertions).
Implemented local offline persistence via SharedPreferences, seed neighbourhood data, SkilloraController state management, and Material 3 purple/white/light-grey theming.
Built all screens with 5-tab bottom navigation (Home, Directory, Requests, Members, Profile), skill CRUD/search/details, request status workflow, and copyable community summary report.
Included Android scaffolding, pubspec.lock, GeneratedPluginRegistrant.java, widget tests, and README build instructions.

### Keylogger Report
The newest log in setup/keylogger/Windows/logs/ is 2026-12-18__13-45-45.log (131 B), last modified 2026-12-18 01:49:50 PM.
It records only two window events (Windows Default Lock Screen and Shut Down Windows) from four days prior to this commit.
No keylogger log from the 2026-12-21/2026-12-22 Skillora development session exists in setup/keylogger/Windows/logs/.
Because no matching session log was captured, no typing activity is attributed to commit 06c8138.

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
