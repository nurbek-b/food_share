#!/usr/bin/env bash
# Release build for the App Store → build/ios/ipa/*.ipa
# Version/build number come from pubspec.yaml (bump them yourself).
set -euo pipefail
cd "$(dirname "$0")/.."

die() { printf '\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }
envval() { grep -E "^$1=" .env | tail -1 | cut -d= -f2- | sed -E "s/^['\"]//; s/['\"]\$//"; }

[[ "$(uname)" == "Darwin" ]] || die "iOS builds need macOS"
command -v flutter >/dev/null || die "flutter not found in PATH"
command -v pod >/dev/null || die "CocoaPods (pod) not found"
[[ -f .env ]] || die ".env is missing"
[[ "$(envval AUTH_TEST_MODE)" == "true" ]] && die "AUTH_TEST_MODE=true in .env"
[[ "$(envval USE_FIREBASE_EMULATOR)" == "true" ]] && die "USE_FIREBASE_EMULATOR=true in .env"
[[ -n "$(envval GOOGLE_MAPS_API_KEY)" ]] || die "GOOGLE_MAPS_API_KEY is empty in .env"
[[ -f ios/Runner/GoogleService-Info.plist ]] || die "ios/Runner/GoogleService-Info.plist is missing"

[[ "${1:-}" == "--clean" ]] && flutter clean
flutter pub get
(cd ios && pod install)
flutter build ipa --release --dart-define-from-file=.env

IPA="$(ls -t build/ios/ipa/*.ipa 2>/dev/null | head -1 || true)"
[[ -n "$IPA" ]] || die "IPA not produced (check signing: Xcode → Runner → Signing & Capabilities)"
printf '\n\033[32m✓ %s/%s\033[0m\n' "$PWD" "$IPA"
