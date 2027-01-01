#!/bin/bash
# ./build-app.sh -> build/app.noindex/Ananta Launcher.app   (.noindex keeps build copies out of Spotlight)
set -euo pipefail
cd "$(dirname "$0")"
VERSION="${VERSION:-0.1.0}"
APP="build/app.noindex/Ananta Launcher.app"
swift build -c release --arch arm64 ${JOBS:+-j "$JOBS"}
BIN="$(swift build -c release --arch arm64 --show-bin-path)"
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Icon/AppIcon.icns "$APP/Contents/Resources/"
cp "$BIN/AnantaLauncher" "$BIN/anantactl" "$APP/Contents/MacOS/"
strip -S -x "$APP/Contents/MacOS/"*   # debug info holds the builder's folder names
if LC_ALL=C grep -aqE "/Users/[A-Za-z0-9]|$USER" "$APP/Contents/MacOS/"*; then echo "the app holds a path or name of this Mac" >&2; exit 1; fi
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Ananta Launcher</string>
  <key>CFBundleIdentifier</key><string>io.github.selcore.ananta-launcher</string>
  <key>CFBundleExecutable</key><string>AnantaLauncher</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>ko</string>
  <key>CFBundleLocalizations</key><array>$(grep '^    case .* = "' Sources/AnantaCore/Language.swift | grep -oE '= "[a-zA-Z0-9-]+"' | sed 's/= "\(.*\)"/<string>\1<\/string>/' | sort -u | tr -d '\n')</array>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.games</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
plutil -lint "$APP/Contents/Info.plist" >/dev/null
codesign --force -s - "$APP/Contents/MacOS/anantactl"
codesign --force -s - "$APP"
codesign --verify --strict "$APP"
echo "Built $APP"
