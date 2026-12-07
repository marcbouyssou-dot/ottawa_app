#!/usr/bin/env bash
set -euo pipefail

cache="${NETLIFY_BUILD_BASE:-/tmp}/ottawa-flutter-3.50.2"
if [ ! -x "$cache/bin/flutter" ]; then
  git clone --depth 1 --branch 3.50.2 https://github.com/flutter/flutter.git "$cache"
fi
export PATH="$cache/bin:$PATH"
export FLUTTER_SUPPRESS_ANALYTICS=true
flutter pub get
flutter build web --release
