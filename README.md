# BugBox

A Flutter app that lets a device owner sign in with Google, collect structured user feedback (details, bug description, screenshots or videos), store it in a local SQL database, and export everything to a CSV file after a biometric check.

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![State](https://img.shields.io/badge/State-BLoC-blue)
![Database](https://img.shields.io/badge/Database-Drift%20(SQLite)-green)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

> Built as an internship assignment: **Flutter User Feedback Application**.

## Download

A signed release APK is available under **[Releases](../../releases)**, so the app can be tried without a Firebase setup.

## Screenshots

| Login | User Details | Bug Description |
|---|---|---|
| ![](assets/screenshots/login.jpg) | ![](assets/screenshots/detail.jpg) | ![](assets/screenshots/description.jpg) |

| Media | Thank You | CSV Export |
|---|---|---|
| ![](assets/screenshots/media.jpg) | ![](assets/screenshots/thanku.jpg) | ![](assets/screenshots/export.jpg) |

## Features

- **Google Sign-In** through Firebase Authentication. Only the signed-in device owner can use the app.
- **Five-screen flow:** Login, User Details, Bug Description, Media Collection, Thank You.
- **Media attachments:** pick several images and a video. Files are copied into the app's own storage so they survive cache cleaning.
- **Local SQL database** (Drift on SQLite) with a dedicated database service layer.
- **CSV export** of all feedback, protected by a **biometric or device-credential check** (fingerprint, face, PIN, pattern or password).
- **Scoped storage:** the CSV is saved to `Downloads/BugBox/` through Android's MediaStore, with no broad storage permission.
- **Clean, animated UI** with a shared theme, page transitions and a thank-you animation.
- **Auto redirect:** the Thank You screen returns to User Details after 3 seconds so the next entry can start.

## App flow

```
Login  ->  User Details  ->  Bug Description  ->  Media Collection  ->  Thank You
              ^                                                            |
              |____________________ auto redirect (3 s) __________________|

User Details -> Export button -> biometric check -> CSV saved to Downloads/BugBox
```

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter and Dart |
| State management | `flutter_bloc` with `equatable` (events and states) |
| Dependency injection | `get_it` |
| Authentication | `firebase_auth`, `google_sign_in` |
| Local database | `drift` (SQLite), `drift_flutter`, `path_provider` |
| Media | `image_picker` |
| Biometric check | `local_auth` |
| CSV | `csv` |
| Device info | `device_info_plus` |
| Dates | `intl` |
| Scoped storage | Android MediaStore through a small Kotlin `MethodChannel` |

## Architecture

The code follows three layers per feature, and dependencies point toward the domain layer.

| Layer | Responsibility | Examples |
|---|---|---|
| **Presentation** | Screens and BLoCs | `LoginScreen`, `FeedbackBloc`, `ExportBloc` |
| **Domain** | Entities and repository interfaces (pure Dart) | `FeedbackEntry`, `FeedbackRepository`, `AuthRepository` |
| **Data** | Real implementations and external services | `FeedbackRepositoryImpl`, `DatabaseService`, `FirebaseAuthRepository` |

Screens never talk to Firebase or Drift directly. They send events to a BLoC, which uses repository interfaces. `get_it` creates and supplies the real implementations, so a data source can be replaced without touching the UI.

### BLoCs

| BLoC | Events | States |
|---|---|---|
| `AuthBloc` | `AuthStarted`, `SignInRequested`, `SignOutRequested` | `AuthInitial`, `AuthLoading`, `Authenticated`, `Unauthenticated`, `AuthFailure` |
| `FeedbackBloc` | `DetailsSubmitted`, `DescriptionSubmitted`, `MediaAdded`, `MediaRemoved`, `FeedbackSubmitted`, `FeedbackReset` | one `FeedbackState` holding the draft and a `status` (editing, saving, success, failure) |
| `ExportBloc` | `ExportRequested` | `ExportState` with a status (idle, working, success, empty, denied, failure) |

### Folder structure

```
lib/
  core/
    di/               # get_it setup
    theme/            # app theme
    utils/            # validators
  features/
    auth/
      domain/         # AppUser, AuthRepository
      data/           # FirebaseAuthRepository
      presentation/   # AuthBloc, LoginScreen
    feedback/
      domain/         # FeedbackEntry, FeedbackRepository
      data/           # Drift tables, AppDatabase, DatabaseService, repository impl,
                      # DeviceInfoService, MediaStorageService
      presentation/   # FeedbackBloc, details, description, media, thank-you screens
    export/
      data/           # BiometricService, CsvBuilder, DownloadsService, ExportService
      presentation/   # ExportBloc
android/.../MainActivity.kt   # MediaStore save through a MethodChannel
```

## Database

Two tables, created with Drift:

- **`feedbacks`**: `id`, `ownerEmail`, `name`, `email`, `contact`, `issue`, `description`, `deviceInfo`, `createdAt`
- **`media_files`**: `id`, `feedbackId` (foreign key), `uri`, `type` (`image` or `video`)

A feedback entry and its media are saved in **one transaction**, so either everything is stored or nothing is.

## CSV export

Columns:

| Device Owner | User Details | Bug/Issue | User Device | Description and Media Links |
|---|---|---|---|---|
| Signed-in Google account | `name \| email \| contact` | Issue title | Manufacturer, model and Android version | Description, followed by the saved media paths |

Export steps:

1. The owner taps the export button.
2. The app asks for a fingerprint, face or device credential check.
3. Only after a successful check does it read the database and build the CSV.
4. The file `bugbox_feedback_<timestamp>.csv` is saved to `Downloads/BugBox/` (Android 10 and above, through MediaStore).

## Security and production notes

- **Owner-only access:** the app requires a Google sign-in, and the export needs an extra biometric check.
- **CSV injection protection:** a cell that starts with `=`, `+`, `-`, `@`, a tab or a carriage return gets a leading `'`, so spreadsheet software won't run it as a formula.
- **Input validation:** required fields are checked before moving to the next screen.
- **Scoped storage:** no broad storage permission is requested.
- **No secrets in the repository:** `google-services.json`, `firebase_options.dart` and signing keys are git-ignored.
- **Error handling:** sign-in, saving and exporting each return a clear error state, shown as a message, never a crash.

## Setup

**Requirements:** Flutter 3.41 or newer, Android SDK, an Android phone or emulator (Android 7.0 / API 24 or newer), and a Firebase project.

1. **Clone and install**
   ```bash
   git clone https://github.com/singhraj09293/<repo-name>.git
   cd <repo-name>
   flutter pub get
   ```
2. **Generate the Drift code**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
3. **Set up Firebase**
   - Create a Firebase project and add an **Android app** with the package name from `android/app/build.gradle` (`applicationId`).
   - Add your **SHA-1** key (run `./gradlew signingReport` inside `android/`). Google Sign-In fails without it.
   - Enable **Google** under Authentication, then Sign-in method.
   - Download `google-services.json` and place it in `android/app/`.
   - Run `flutterfire configure` to generate `lib/firebase_options.dart`.
4. **Run**
   ```bash
   flutter run
   ```

> Google Sign-In and the biometric prompt need a **real device** (or an emulator with a Google account and a screen lock set).

## Design decisions

The reasoning, challenges and improvements are written up in [`DESIGN.md`](DESIGN.md).

## Known limitations and future improvements

- Media files stay in the app's private folder, and the CSV lists their paths. Exporting the media to shared storage would be the next step.
- On Android 9 and below, the CSV is saved to the app's own folder.
- Add unit tests for the BLoCs with `bloc_test`, and widget tests for the forms.
- Encrypt the local database (for example with SQLCipher).
- Cloud sync of feedback entries, and pagination for large lists.
- Stricter email and phone validation, and length limits.
- CI with GitHub Actions to run tests and build the APK, plus release signing and code obfuscation.

## Author

**Raj Singh** · [GitHub](https://github.com/singhraj09293) · singhraj09293@gmail.com