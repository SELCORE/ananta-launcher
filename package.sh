#!/bin/bash
# ./package.sh -> build/AnantaLauncher.dmg and .zip of the app that build-app.sh made
set -euo pipefail
cd "$(dirname "$0")"
APP="build/app.noindex/Ananta Launcher.app"
codesign --verify --strict "$APP"
STAGE="$(mktemp -d)"; trap 'rm -rf "$STAGE"' EXIT
ditto --norsrc --noextattr "$APP" "$STAGE/Ananta Launcher.app"
rm -f build/AnantaLauncher.zip build/AnantaLauncher.dmg
ditto -c -k --norsrc --noextattr --keepParent "$STAGE/Ananta Launcher.app" build/AnantaLauncher.zip
ln -s /Applications "$STAGE/Applications"
hdiutil create -quiet -volname "Ananta Launcher" -srcfolder "$STAGE" -format UDZO build/AnantaLauncher.dmg
(cd build && shasum -a 256 AnantaLauncher.dmg AnantaLauncher.zip)
