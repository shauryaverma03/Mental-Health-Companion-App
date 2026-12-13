# Saathi

Saathi contains separate Flutter and native Swift applications, a React website, and a Node API. The Flutter app is the Google Play application (`com.company.Saathi`, version `1.0.2+8`).

| Folder | Purpose |
| --- | --- |
| `apps/flutter/` | Current Flutter app: Dart source, Android/iOS runners, assets, tests |
| `apps/ios-native/` | Independent SwiftUI/Xcode app; not the Flutter iOS runner |
| `apps/web/` | React website with its own dependencies and Firebase configuration |
| `services/backend/` | Node API, Firebase rules, moderation/deletion pages and backend tests |
| `scripts/` | Release checks and local development launchers |
| `docs/` | Architecture, current review, release notes and project history |
| `archive/` | Previous Flutter copy and superseded root/editor files; reference only |
| `local/` | Private local QA evidence, release artifacts and upload-key reset material |

Open `Saathi.code-workspace` in VS Code to see each active project separately without the archives.

## Flutter

```sh
cd apps/flutter
flutter pub get
flutter run --target lib/main.dart --dart-define=BACKEND_URL=https://your-reviewed-api.example
```

Normal startup uses Firebase sign-in and has no demo banner, automatic test login, or emulator configuration. An unconfigured API fails closed; Firebase sign-in and local features do not configure the backend automatically.

For offline development, use the separate emulator entry point. It has the same interface without a demo banner; chat responses from the local backend remain explicitly simulated. In separate terminals, from the repository root:

```sh
./scripts/start_local_emulators.sh
./scripts/start_local_backend.sh
./scripts/run_local_flutter.sh
```

The local app starts at normal onboarding/sign-in. Use `LOCAL_AUTO_SIGN_IN=true ./scripts/run_local_flutter.sh` for an automatically created disposable emulator user. Never use `lib/main_local.dart` for a store build. Editor launch configurations support normal Flutter and local emulators.

## Swift, website and API

Open `apps/ios-native/MentalHealthCompanion.xcodeproj` for the independent Swift app. It is an older implementation and does not yet have the Flutter app's authenticated backend, privacy, deletion and moderation integration. See [the review](docs/CODE_REVIEW.md).

The website runs with `npm ci` and `npm start` from `apps/web/`. The backend runs with its own dependencies/configuration from `services/backend/`; see [backend instructions](services/backend/README.md). These projects do not share a Firebase configuration automatically.

## Verification and Google Play release

```sh
cd apps/flutter
flutter analyze --no-fatal-infos lib test
flutter test
```

From `services/backend`, run `npm test`. From the repository root, run `./scripts/build_release.sh` to create a production Android App Bundle after configuring the reviewed HTTPS backend and the accepted Play upload key in `apps/flutter/android/key.properties`. Relative `storeFile` values resolve from `apps/flutter/android/app/`.

The release script checks signing configuration, backend identity/privacy approval, analysis and tests, and builds only `lib/main.dart`. Local emulator flags are rejected by release startup. [Current release requirements](docs/release/GOOGLE_PLAY.md) distinguish completed cleanup from the remaining deployment work.

Earlier reports retain the paths and status that applied when they were written. [Project history](docs/project-history.md), `local/qa/`, and `archive/` are historical references, not alternative build roots.
