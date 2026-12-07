#!/usr/bin/env bash
# Content → bundle → web build → APK → phone, in one command.
# Usage: bash scripts/build-apk.sh              build and install on the phone
#        bash scripts/build-apk.sh --no-install build only
# Guide (phone settings, traps): memofun-front/docs/capacitor.helper.md
# The APK holds material derived from copyrighted courses: never share it.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
api="$root/memofun-api"
front="$root/memofun-front"
bundle="${BUNDLE_DIR:-$(dirname "$root")/memofun-bundle}"   # outside every repository
sdk="${ANDROID_HOME:-$HOME/Android/Sdk}"
adb="$sdk/platform-tools/adb"
apk="$front/android/app/build/outputs/apk/debug/app-debug.apk"

step() { printf '\n▶ %s\n' "$*"; }
fail() { printf '\n✖ %s\n' "$*" >&2; exit 1; }

install=true
case "${1:-}" in
  '') ;;
  --no-install) install=false ;;
  *) fail "Unknown option: $1 (only --no-install)" ;;
esac

# Checked first, so that a phone that is not ready does not cost a whole build.
if $install; then
  step "Phone"
  [ -x "$adb" ] || fail "adb not found: $adb"
  devices="$("$adb" devices | awk 'NR > 1 && NF == 2 { print $2 }')"
  [ "$devices" = "device" ] || fail "Need exactly one authorized phone (adb says: ${devices:-no device}).
  Auto Blocker off, USB debugging on, screen unlocked, accept the popup."
  echo "ready"
fi

step "Bundle from the content"
(cd "$api" && CONTENT_EXTRA_QUIZ_FILES= pnpm content:bundle --out "$bundle")
[ -f "$bundle/manifest.json" ] || fail "No bundle in $bundle"
rm -rf "$front/src/assets/bundle"          # no pack of an earlier build stays
mkdir -p "$front/src/assets/bundle"
cp -r "$bundle/." "$front/src/assets/bundle/"

step "Web build"
rm -rf "$front/android/app/src/main/assets/public"
build_number="$(cd "$front" && node scripts/write-build-info.js --print-build)"
(cd "$front" && pnpm nx build)

step "APK"
(cd "$front" && pnpm exec cap sync android)
(cd "$front/android" && ./gradlew assembleDebug -PbuildNumber="$build_number")

step "Checks"
files="$(unzip -l "$apk")"
grep -q 'assets/public/assets/bundle/manifest.json' <<<"$files" || fail "The bundle is not in the APK"
if grep -q 'assets/public/assets/courses/' <<<"$files"; then fail "Course slides are in the APK"; fi
aapt2="$(ls "$sdk"/build-tools/*/aapt2 | sort -V | tail -1)"
permissions="$("$aapt2" dump permissions "$apk")"
if grep -q 'android.permission.INTERNET' <<<"$permissions"; then fail "The APK asks for network access"; fi
echo "bundle in, no course slides, no network permission"

if $install; then
  step "Install (progress is kept)"
  "$adb" install -r "$apk"
  printf '\n✔ Installed. Now switch USB debugging off and Auto Blocker back on.\n'
else
  printf '\n✔ APK ready: %s\n' "$apk"
fi
