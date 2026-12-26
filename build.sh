#!/bin/zsh
set -eu
cd "${0:A:h}"
APP="$PWD/Logibat.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" .build/module-cache
xcrun swiftc -O -module-cache-path "$PWD/.build/module-cache" -target "$(uname -m)-apple-macosx13.0" Sources/Battery.swift Sources/Icons.swift Sources/main.swift -o "$APP/Contents/MacOS/Logibat" -framework AppKit -framework IOKit -framework ServiceManagement
cp Info.plist "$APP/Contents/Info.plist"
# Stamp only the bundled copy so the tracked Info.plist stays unchanged, and do it before signing.
if [[ -n "${VERSION:-}" ]]; then
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Contents/Info.plist"
fi
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
echo "Built: $APP"
