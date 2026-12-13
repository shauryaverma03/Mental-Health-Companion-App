# Saathi Flutter app

This is the canonical Android/Google Play project. Its `ios/` directory is Flutter's iOS runner; the independent SwiftUI app lives in `../ios-native/`.

- `lib/main.dart`: normal Firebase authentication and production entry point.
- `lib/main_local.dart`: explicit debug-only Firebase emulator entry point, without a persistent demo banner. Optional disposable-user sign-in is controlled by `LOCAL_AUTO_SIGN_IN`.
- `lib/services/`: authenticated API calls, account storage, privacy and auth.
- `lib/pages/`, `lib/components/`, `lib/widgets/`, `lib/themes/`, `lib/util/`: existing interface and feature code, preserved to keep imports stable.
- `test/`: existing regression tests and backend transport checks.

Run development and release scripts from `../../scripts/`. See the repository README for setup, including the required verified production backend and Play upload key. Generated cache/build folders can be recreated by Flutter; they are not source.
