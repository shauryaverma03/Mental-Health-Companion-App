#!/bin/sh
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_dir/services/backend"
# The server refuses startup unless these exact loopback endpoints are set.
export FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9098
export FIRESTORE_EMULATOR_HOST=127.0.0.1:8085
export NODE_ENV=development
exec node src/server-local.js
