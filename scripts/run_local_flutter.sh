#!/bin/sh
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_dir/apps/flutter"
if ! curl --silent --output /dev/null --connect-timeout 2 http://127.0.0.1:9098/; then
  printf '%s\n' 'Local Authentication is offline. Run ./scripts/start_local_emulators.sh first, or use ./scripts/run_firebase_flutter.sh for real Firebase sign-in.' >&2
  exit 1
fi
printf '%s\n' 'Starting local emulators mode. Chat uses simulated replies; no production backend is configured.'
exec flutter run --target lib/main_local.dart \
  --dart-define=LOCAL_SIMULATOR_MODE=true \
  --dart-define=ALLOW_LOCAL_BACKEND=true \
  --dart-define=BACKEND_URL=http://127.0.0.1:3002 \
  --dart-define="LOCAL_AUTO_SIGN_IN=${LOCAL_AUTO_SIGN_IN:-false}" "$@"
