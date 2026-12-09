#!/usr/bin/env bash
# Builds the Flutter web app with config injected from env vars.
# Used by Netlify (netlify.toml) and by the web-build job in .github/workflows/ci.yml.
set -euo pipefail

: "${SUPABASE_URL:?SUPABASE_URL is not set in Netlify environment variables}"
: "${SUPABASE_PUBLISHABLE_KEY:?SUPABASE_PUBLISHABLE_KEY is not set in Netlify environment variables}"
FCM_VAPID_KEY="${FCM_VAPID_KEY:-}"
FLUTTER_VERSION="${FLUTTER_VERSION:-stable}"

# CI (GitHub Actions) installs Flutter itself and sets USE_SYSTEM_FLUTTER=1.
# Netlify does not, so there the pinned SDK is cloned (and cached) as before.
if [ "${USE_SYSTEM_FLUTTER:-0}" = "1" ]; then
  command -v flutter >/dev/null || { echo "USE_SYSTEM_FLUTTER=1 but flutter is not on PATH" >&2; exit 1; }
else
  FLUTTER_DIR="${HOME}/flutter-${FLUTTER_VERSION}"
  if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
    git clone --depth 1 --branch "${FLUTTER_VERSION}" \
      https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
  fi
  export PATH="${FLUTTER_DIR}/bin:${PATH}"
fi

flutter --version
flutter config --enable-web --no-analytics >/dev/null
flutter pub get

flutter build web --release \
  --dart-define=SUPABASE_URL="${SUPABASE_URL}" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="${SUPABASE_PUBLISHABLE_KEY}" \
  --dart-define=FCM_VAPID_KEY="${FCM_VAPID_KEY}"
