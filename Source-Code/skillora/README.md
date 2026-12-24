# Skillora — Community Skill Directory (Flutter Android App)

A simple, offline-first **Flutter & Dart** Android mobile application that helps neighbourhood residents discover skills, share information, and coordinate community needs.

## Features
- **Home Dashboard**: Displays total community members, registered skills, total requests, completed needs, quick actions, recent skills, and active requests.
- **Skill Directory**: Add, view, edit, delete, search, and filter community skills by category.
- **Skill Details**: Shows member name, skill name, category, description, neighbourhood, availability, and optional contact details.
- **Community Members**: Groups registered skills by resident with search and member profile view.
- **Community Requests**: Create, edit, delete, and filter requests with one-tap status updates (`Open`, `In Progress`, `Completed`).
- **Community Summary**: Organized breakdown of skills by category, skills by neighbourhood, and requests by status, with copyable plain-text summary report.
- **Local Offline Storage**: All data is saved locally using `shared_preferences`. No Firebase, no online backend, no login required.
- **Theme**: Clean purple (`#6D28D9`), white (`#FFFFFF`), and light grey (`#F3F4F6`) Material 3 design with 5-tab bottom navigation (`Home`, `Directory`, `Requests`, `Members`, `Profile`).

## Clean Project Architecture (`lib/`)

```text
lib/
├── main.dart                     # Entry point wrapping app in SkilloraProvider
├── models/                       # SkillRecord, CommunityRequest, CommunityMember
├── providers/                    # SkilloraProvider (InheritedNotifier) + controller export
├── screens/                      # Home, Directory, Detail, Forms, Requests, Members, Summary, Profile
├── services/                     # StorageService, SeedDataService, SummaryService
├── theme/                        # Purple/white/light-grey Material 3 theme
├── utilities/                    # AppConstants, Validators, Formatters, AppDialogs
├── widgets/                      # StatCard, SkillCard, RequestCard, StatusBadge, EmptyState
├── data/                         # Existing LocalStorageService & SeedData (preserved)
└── state/                        # Existing SkilloraController (preserved)
```

## How to Run & Build on Android
> Run these commands from `Source-Code/skillora/` on a machine with **Flutter SDK** and **Android SDK** installed.

```powershell
cd Source-Code/skillora

# 1. Fetch dependencies
flutter pub get

# 2. Generate any missing platform wrapper files (if needed)
#    (gradlew, launcher icons, etc.)
flutter create . --platforms=android --org com.example --project-name skillora

# 3. Verify code & run tests
flutter analyze
flutter test

# 4. Run on a connected Android phone or emulator
flutter run

# 5. Build installable Android APK
flutter build apk --release
```

The release APK will be generated at:
`build/app/outputs/flutter-apk/app-release.apk`
