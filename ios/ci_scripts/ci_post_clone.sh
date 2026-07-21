#!/bin/sh

# Prepare Flutter and CocoaPods on Xcode Cloud's temporary macOS machine.
set -e

run_with_retries() {
  retry_attempt=1
  retry_limit=3

  while true; do
    if "$@"; then
      return 0
    fi

    if [ "$retry_attempt" -ge "$retry_limit" ]; then
      echo "Command failed after $retry_limit attempts: $*" >&2
      return 1
    fi

    echo "Command failed; retrying ($retry_attempt/$retry_limit): $*" >&2
    sleep $((retry_attempt * 5))
    retry_attempt=$((retry_attempt + 1))
  done
}

cd "$CI_PRIMARY_REPOSITORY_PATH"
"$CI_PRIMARY_REPOSITORY_PATH/scripts/sync_version_from_file.sh"

git clone https://github.com/flutter/flutter.git --depth 1 --branch 3.41.4 "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"

flutter precache --ios
flutter pub get
# Generate the iOS build settings on the clean Xcode Cloud checkout before
# CocoaPods and Xcode archive the app.
run_with_retries flutter build ios --config-only --release

HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
cd ios
run_with_retries pod install
