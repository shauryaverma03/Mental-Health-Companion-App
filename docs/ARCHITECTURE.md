# Code layout and boundaries

## Applications

`apps/flutter` is the maintained Google Play app. It uses Firebase Authentication, authenticated HTTP calls to the Node API, and account-scoped secure local storage. The existing pages, components, widgets, themes and utilities stay together; moving every Dart file would create unnecessary import churn during this structural cleanup.

`apps/ios-native` is a separate SwiftUI implementation and Xcode project. It has its own assets, Firebase plist and Swift Package Manager dependencies. Flutter's `apps/flutter/ios` runner is required for Flutter simulator/device builds and remains inside the Flutter project.

`apps/web` is the original React website. Its package manifest and lockfile remain together. Its Firebase project and browser-side chat implementation differ from those in the maintained Flutter app.

## Backend

`services/backend/src/server.js` starts the real API. Production configuration comes from environment variables; `.env.example` lists required names. Auth middleware verifies Firebase ID tokens and derives ownership from the authenticated user. Firestore storage, AI generation, account deletion, consent and moderation live here.

`services/backend/src/server-local.js` is explicitly for disposable emulators. It seeds local demonstration content and supplies simulated chat responses. Only `scripts/start_local_backend.sh` starts it; the release script never does.

## Development versus release

The normal Flutter entry point is `lib/main.dart`. Emulator setup and optional test-account creation live in `lib/main_local.dart`, which refuses release execution. The login interface contains no test banner. Local development launchers print the environment in the terminal, and simulated local chat replies remain labeled as simulated.

Backend transport accepts HTTPS, or loopback HTTP only in a debug build with `ALLOW_LOCAL_BACKEND=true`. A release cannot enable either local flag. The release script selects the normal entry point explicitly and retains its signing and verified-backend preflight.

## Preserved local material

`local/qa` contains the previous QA logs and source snapshot. `local/releases` contains the previous unsigned bundle and private upload-key reset material. These folders are excluded from version control. No signing material or previous source was deleted. `archive/flutter-legacy` retains the older duplicated Flutter app and is not analyzed or built by the active app's checks.
