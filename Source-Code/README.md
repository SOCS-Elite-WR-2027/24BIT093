# Source-Code/

Skillora — Local Community Skill Directory.

This folder contains two implementations:

## Full-stack web app (React + Tailwind CSS + Express + MySQL)

Folders: `backend/` (Express REST API), `frontend/` (React + Vite + Tailwind CSS), `scripts/` (dev runner), and the root `package.json` workspace scripts.

```powershell
cd Source-Code
npm --prefix backend install
npm --prefix frontend install
npm --prefix backend run db:init   # creates the `skillora` MySQL database, schema, and seed rows
npm run dev                        # API on http://localhost:5000, UI on http://localhost:5173
npm run build                      # production build of the frontend
```

- Copy `backend/.env.example` to `backend/.env` and fill in your MySQL credentials.
- With `DB_MODE=auto` (default) the API falls back to an in-memory demo store when MySQL is unreachable; set `DB_MODE=mysql` to require MySQL.
- The Admin tab can reset demo data only while running in the in-memory fallback mode.

## Flutter app (`skillora/`)

The Flutter application lives in `Source-Code/skillora/`. Run `flutter` commands from that folder:

```powershell
cd Source-Code/skillora
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
cd Source-Code
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

