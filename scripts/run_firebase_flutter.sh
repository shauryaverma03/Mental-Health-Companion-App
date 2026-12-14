#!/bin/sh
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_dir/apps/flutter"
printf '%s\n' 'Starting real Firebase Authentication. Accounts and sign-ins use Firebase project saathi-9c122.'
if [ -n "${SAATHI_BACKEND_URL:-}" ]; then
  exec flutter run --target lib/main.dart --dart-define="BACKEND_URL=$SAATHI_BACKEND_URL" "$@"
fi
exec flutter run --target lib/main.dart "$@"
