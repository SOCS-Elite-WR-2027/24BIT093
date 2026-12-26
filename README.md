# Skillora — Community Skill Directory

Skillora is a neighbourhood community skill directory that helps residents discover local skills, share what they can offer, coordinate community needs, and let administrators keep the directory accurate.

## Application Name

**Skillora** (Local Community Skill Directory)

## Application ID

- **Android package / application ID:** `com.example.skillora`
- **Flutter project name:** `skillora`
- **Web/API project names:** `skillora` (workspace), `skillora-frontend`, `skillora-backend`
- **Version:** `1.0.0`

## Application Features

- **Authentication:** Email/password registration and login with Remember Me, password reset, and a setup screen when Firebase config is missing.
- **Home Dashboard:** Summary of community members, registered skills, requests, completed needs, quick actions, recent skills, and active requests.
- **Skill Directory:** Add, view, edit, delete, search, and filter skill records by category, zone, availability, and status.
- **Skill Details:** Resident name, skill category, proficiency, description, neighbourhood zone, availability, contact details, tags, and status badge.
- **Resident Discovery:** Browse residents grouped by their skills, skill counts, zones, availability, and profile details.
- **Community Needs / Requests:** Post requests, match them to an existing skill or resident, update status (`Open` -> `Matched` -> `Resolved`), and record follow-up notes.
- **Community Members:** Group skills by resident with search, member profiles, and connection requests.
- **Community Posts:** Share updates, comment on posts, and report inappropriate content.
- **Notifications:** In-app notifications for connection requests, comments, and moderation updates.
- **Admin Console:** Verify, flag, archive, edit, or delete records; manage pending moderation queues; reset demo data in local/in-memory mode.
- **Summary Report:** Category and zone breakdowns plus a copyable/exportable plain-text directory summary.
- **Offline-First Local Mode:** Local persistence via `shared_preferences` and seeded demo data so the app works without a backend.
- **Theming:** Responsive Material 3 interface with light and dark mode support.
- **Full-Stack Web Variant:** React + Tailwind CSS frontend backed by an Express REST API with MySQL persistence or an automatic in-memory fallback store.

## End Users

- **Neighbourhood residents** looking for local help or wanting to offer their skills.
- **Skilled volunteers and service providers** (repair helpers, tutors, caregivers, cooks, gardeners, drivers, tech helpers, crafters).
- **Community administrators and moderators** who verify listings, handle reports, and maintain directory quality.
- **Residents' associations and community coordinators** who track community needs and follow-ups.
- **Students and learners** searching for local tutoring, mentoring, or coaching support.

## Technical Flow

### Mobile / Flutter Application (`Source-Code/skillora/`)

1. **Presentation layer:** Flutter screens and widgets with Material 3 light/dark themes, responsive layouts, and `NavigationBar`/`NavigationRail` navigation.
2. **State and services:** Providers/controllers coordinate screen state and call domain services for authentication, skills, connections, community posts, notifications, profiles, storage, and summaries.
3. **Data layer:** Firebase Auth for identity, Cloud Firestore for users/skills/posts/comments/requests/notifications/reports, and Firebase Storage for profile images.
4. **Offline-capable fallback:** Versioned JSON payloads stored in `shared_preferences` with seeded neighbourhood data and validation utilities for local mode and tests.
5. **Platform delivery:** Flutter builds the Android APK (`apk/skillora-1.0.0.apk`) and web target; Firebase setup is loaded conditionally from `google-services.json`.

### Full-Stack Web Application (`Source-Code/backend/` and `Source-Code/frontend/`)

1. **Frontend:** React 18 + Vite + Tailwind CSS single-page app with tabs for Summary, Directory, Discover, Needs, and Admin, calling the REST API through a shared API client.
2. **Backend:** Express REST API with CORS, JSON validation, centralized error handling, and routes for `/api/health`, `/api/skills`, `/api/residents`, `/api/needs`, and `/api/summary` (including `/export` and `/reset-demo`).
3. **Database:** MySQL schema (`residents`, `skills`, `community_needs`) with foreign keys, seed data, and an initialization script (`npm run db:init`).
4. **Storage modes:** `DB_MODE=auto` connects to MySQL when available and falls back to an in-memory demo store otherwise; `DB_MODE=mysql` requires a live MySQL connection.
5. **Build and delivery:** `npm run build` produces the frontend bundle in `Source-Code/frontend/dist/`; production API starts with `npm start`.

## Repository Layout

```text
Source-Code/
├── skillora/        # Flutter Android/web application
├── backend/         # Express + MySQL REST API
├── frontend/        # React + Vite + Tailwind CSS UI
├── scripts/         # Workspace dev runner
├── package.json     # npm workspace scripts
└── README.md        # Source-Code run instructions
```

## Quick Start

### Flutter app

```powershell
cd Source-Code/skillora
flutter pub get
flutter run -d chrome --web-port=8080
flutter run
flutter build apk --release
```

### Web full-stack app

```powershell
cd Source-Code
npm --prefix backend install
npm --prefix frontend install
npm --prefix backend run db:init
npm run dev
```
