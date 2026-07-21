#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$ROOT_DIR/VERSION"
PUBSPEC_FILE="$ROOT_DIR/pubspec.yaml"

if [[ ! -f "$VERSION_FILE" ]]; then
  echo "Missing VERSION file at $VERSION_FILE" >&2
  exit 1
fi

APP_VERSION="$(tr -d '[:space:]' < "$VERSION_FILE")"

if [[ ! "$APP_VERSION" =~ ^[0-9]+(\.[0-9]+){2}(\+[0-9]+)?$ ]]; then
  echo "VERSION must look like 1.2.3 or 1.2.3+4; got '$APP_VERSION'" >&2
  exit 1
fi

APP_MARKETING_VERSION="${APP_VERSION%%+*}"
if [[ "$APP_VERSION" == *+* ]]; then
  APP_BUILD_NUMBER="${APP_VERSION##*+}"
else
  APP_BUILD_NUMBER=1
fi

TMP_FILE="$(mktemp)"
awk -v app_version="$APP_VERSION" '
  /^version:[[:space:]]*/ {
    print "version: " app_version
    updated = 1
    next
  }
  { print }
  END {
    if (!updated) {
      exit 1
    }
  }
' "$PUBSPEC_FILE" > "$TMP_FILE" || {
  rm -f "$TMP_FILE"
  echo "Could not find a version: entry in pubspec.yaml" >&2
  exit 1
}

mv "$TMP_FILE" "$PUBSPEC_FILE"

MARKETING_VERSION="$APP_MARKETING_VERSION"
if [[ "$MARKETING_VERSION" =~ ^([0-9]+\.[0-9]+)\.0$ ]]; then
  MARKETING_VERSION="${BASH_REMATCH[1]}"
fi

MACOS_APP_INFO_FILE="$ROOT_DIR/macos/Runner/Configs/AppInfo.xcconfig"
if [[ -f "$MACOS_APP_INFO_FILE" ]]; then
  TMP_FILE="$(mktemp)"
  awk -v marketing_version="$MARKETING_VERSION" '
    /^ALLCHECK_MARKETING_VERSION[[:space:]]*=/ {
      print "ALLCHECK_MARKETING_VERSION = " marketing_version
      updated = 1
      next
    }
    { print }
    END {
      if (!updated) {
        print ""
        print "// The customer-facing Mac App Store version."
        print "ALLCHECK_MARKETING_VERSION = " marketing_version
      }
    }
  ' "$MACOS_APP_INFO_FILE" > "$TMP_FILE"
  mv "$TMP_FILE" "$MACOS_APP_INFO_FILE"
fi

WATCH_VERSION_FILE="$ROOT_DIR/ios/AllCheckWatch/Version.xcconfig"
if [[ -f "$WATCH_VERSION_FILE" ]]; then
  TMP_FILE="$(mktemp)"
  awk \
    -v marketing_version="$APP_MARKETING_VERSION" \
    -v build_number="$APP_BUILD_NUMBER" '
    /^ALLCHECK_WATCH_MARKETING_VERSION[[:space:]]*=/ {
      print "ALLCHECK_WATCH_MARKETING_VERSION = " marketing_version
      marketing_updated = 1
      next
    }
    /^ALLCHECK_WATCH_BUILD_NUMBER[[:space:]]*=/ {
      print "ALLCHECK_WATCH_BUILD_NUMBER = " build_number
      build_updated = 1
      next
    }
    { print }
    END {
      if (!marketing_updated || !build_updated) {
        exit 1
      }
    }
  ' "$WATCH_VERSION_FILE" > "$TMP_FILE" || {
    rm -f "$TMP_FILE"
    echo "Could not update Apple Watch version settings." >&2
    exit 1
  }
  mv "$TMP_FILE" "$WATCH_VERSION_FILE"
fi

echo "Synced Flutter and Apple Watch to VERSION ($APP_VERSION); Mac display version is $MARKETING_VERSION."
