#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# The Flutter Watch-companion path requires a concrete device and omits -sdk.
# Xcode 27.2 rejects that destination here. A generic destination builds both
# simulator platforms correctly without forcing the Watch target to use iOS SDK.
if [[ -z "${DEVELOPER_DIR:-}" ]]; then
  for candidate in /Applications/Xcode.app/Contents/Developer /Applications/Xcode-beta.app/Contents/Developer; do
    if [[ -x "$candidate/usr/bin/xcodebuild" ]]; then
      export DEVELOPER_DIR="$candidate"
      break
    fi
  done
fi
./flutterw build ios --config-only --debug --no-codesign
xcodebuild build \
  -workspace ios/Runner.xcworkspace \
  -scheme Runner \
  -configuration Debug \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO "$@"
