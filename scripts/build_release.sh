#!/bin/sh
# Run from any directory; always builds the canonical Flutter app in apps/flutter.
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
project_dir="$repo_dir/apps/flutter"
cd "$project_dir"
if [ ! -f android/key.properties ]; then
  echo 'Missing android/key.properties. Restore the upload key accepted by the existing Play listing.' >&2
  echo 'Do not use a debug key or a newly generated key for this update.' >&2
  exit 1
fi
if [ -n "${ORG_GRADLE_PROJECT_unsignedRelease:-}" ]; then
  echo 'Unset ORG_GRADLE_PROJECT_unsignedRelease before making a publishable release.' >&2
  exit 1
fi
python3 "$repo_dir/scripts/check_backend_release.py"
flutter pub get
flutter analyze --no-fatal-infos lib test
flutter test --reporter expanded
flutter build appbundle --release --target lib/main.dart --build-name=1.0.2 --build-number=8 --dart-define="BACKEND_URL=$SAATHI_BACKEND_URL"
printf '%s\n' "Bundle: $project_dir/build/app/outputs/bundle/release/app-release.aab"
