#!/usr/bin/env bash
# Release build for Google Play → build/app/outputs/bundle/release/app-release.aab
# Version/build number come from pubspec.yaml (bump them yourself).
set -euo pipefail
cd "$(dirname "$0")/.."

die() { printf '\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }
envval() { grep -E "^$1=" .env | tail -1 | cut -d= -f2- | sed -E "s/^['\"]//; s/['\"]\$//"; }

command -v flutter >/dev/null || die "flutter not found in PATH"
[[ -f .env ]] || die ".env is missing"
[[ "$(envval AUTH_TEST_MODE)" == "true" ]] && die "AUTH_TEST_MODE=true in .env"
[[ "$(envval USE_FIREBASE_EMULATOR)" == "true" ]] && die "USE_FIREBASE_EMULATOR=true in .env"
[[ -n "$(envval GOOGLE_MAPS_API_KEY)" ]] || die "GOOGLE_MAPS_API_KEY is empty in .env"
[[ -f android/key.properties ]] || die "android/key.properties is missing"
KEYSTORE="$(grep -E '^storeFile=' android/key.properties | cut -d= -f2-)"
[[ -f "$KEYSTORE" ]] || die "Keystore not found: $KEYSTORE"
[[ -f android/app/google-services.json ]] || die "android/app/google-services.json is missing"

# Gradle 8.14 does not run on JDK 25 — use JDK 21 when available.
if [[ -x /usr/libexec/java_home ]] && JH="$(/usr/libexec/java_home -v 21 2>/dev/null)"; then
  export JAVA_HOME="$JH" PATH="$JH/bin:$PATH"
fi

[[ "${1:-}" == "--clean" ]] && flutter clean
flutter pub get
flutter build appbundle --release --dart-define-from-file=.env

AAB="build/app/outputs/bundle/release/app-release.aab"
[[ -f "$AAB" ]] || die "AAB not produced"
printf '\n\033[32m✓ %s/%s\033[0m\n' "$PWD" "$AAB"
