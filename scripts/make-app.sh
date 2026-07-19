#!/bin/zsh
# Builds OpenClip in release mode and packages it as a proper .app bundle,
# so Accessibility permission is granted to the app itself (not your terminal).
set -euo pipefail

cd "$(dirname "$0")/.."

APP_NAME="OpenClip"
BUILD_DIR=".build/release"
APP_DIR="dist/${APP_NAME}.app"

echo "Building release binary..."
swift build -c release

echo "Assembling ${APP_DIR}..."
rm -rf "dist"
mkdir -p "${APP_DIR}/Contents/MacOS" "${APP_DIR}/Contents/Resources"

cp "${BUILD_DIR}/${APP_NAME}" "${APP_DIR}/Contents/MacOS/${APP_NAME}"
cp "assets/${APP_NAME}.icns" "${APP_DIR}/Contents/Resources/${APP_NAME}.icns"

cat > "${APP_DIR}/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>OpenClip</string>
    <key>CFBundleIdentifier</key>
    <string>org.openclip.app</string>
    <key>CFBundleName</key>
    <string>OpenClip</string>
    <key>CFBundleIconFile</key>
    <string>OpenClip</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

echo "Ad-hoc code signing..."
codesign --force --deep --sign - "${APP_DIR}"

echo ""
echo "Done: ${APP_DIR}"
echo "Move it to /Applications, launch it, then grant Accessibility permission in"
echo "System Settings > Privacy & Security > Accessibility."
