#!/bin/sh

# Prepare Flutter and CocoaPods on Xcode Cloud's temporary macOS machine.
set -e

cd "$CI_PRIMARY_REPOSITORY_PATH"
"$CI_PRIMARY_REPOSITORY_PATH/scripts/sync_version_from_file.sh"

git clone https://github.com/flutter/flutter.git --depth 1 --branch 3.41.4 "$HOME/flutter"
export PATH="$HOME/flutter/bin:$PATH"

flutter precache --macos
flutter pub get

HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
cd macos
pod install
