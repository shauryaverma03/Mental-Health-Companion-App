# Cleanup validation — 14 December 2026

| Check | Result |
| --- | --- |
| Flutter dependency relocation | `flutter pub get --offline` succeeded without dependency upgrades |
| Flutter static analysis | No errors or warnings; 47 informational lint notices |
| Flutter regression tests | 19 passed, with the local backend override enabled during unsafe-origin testing |
| Backend unit/API tests | 8 passed against synthetic local test data |
| Android build | Debug APK built successfully from `apps/flutter` using the normal `lib/main.dart` entry point |
| Android artifact identity | `com.company.Saathi`, version `1.0.2` / code `8`, min SDK 24, target/compile SDK 36 |
| iOS Flutter build | Debug simulator build succeeded from the relocated project |
| Simulator visual check | Welcome screen rendered successfully without the yellow local-test banner |
| Project metadata | Active JSON config, shell scripts and both Xcode project files validated |
| Release guard | Correctly refuses missing accepted upload-key configuration |

Android output: `apps/flutter/build/app/outputs/flutter-apk/app-debug.apk`. This is a development APK, not an uploadable Google Play App Bundle.

The simulator preview uses the explicit debug-only `lib/main_local.dart` entry point with localhost Firebase emulators and API. It has no persistent local-demo banner, no automatic test sign-in by default, and retains simulated responses in the local backend. The normal production entry point is `lib/main.dart`.

The website dependencies are not installed, so a web production build was not run. The separate Swift project was structurally validated; its unfinished authentication/backend/features require their own implementation and device validation.

No production database, Firebase rules, deployed service, Play listing or signing registration was changed. Production release requirements are in `release/GOOGLE_PLAY.md`.
