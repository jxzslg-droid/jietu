#!/bin/bash

APP_NAME="Jietu"
BUILD_DIR=".build/release"
APP_BUNDLE="${APP_NAME}.app"
CONTENTS_DIR="${APP_BUNDLE}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "Building ${APP_NAME}..."
swift build -c release

if [ $? -ne 0 ]; then
    echo "Build failed."
    exit 1
fi

echo "Creating App Bundle..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${MACOS_DIR}"
mkdir -p "${RESOURCES_DIR}"

# Copy executable
cp "${BUILD_DIR}/${APP_NAME}" "${MACOS_DIR}/"

# Copy Info.plist
cp "Info.plist" "${CONTENTS_DIR}/"

# Copy Icon
if [ -f "AppIcon.icns" ]; then
    cp "AppIcon.icns" "${RESOURCES_DIR}/"
fi

# Clean up attributes (remove quarantine)
xattr -cr "${APP_BUNDLE}"

# Sign the app (ad-hoc signing with entitlements)
# --options runtime: enables Hardened Runtime
codesign --force --deep --options runtime --entitlements "Jietu.entitlements" --sign - "${APP_BUNDLE}"

echo "App Bundle created at ${APP_BUNDLE}"

# Create DMG
DMG_NAME="${APP_NAME}.dmg"
echo "Creating DMG..."
rm -f "${DMG_NAME}"
hdiutil create -volname "${APP_NAME}" -srcfolder "${APP_BUNDLE}" -ov -format UDZO "${DMG_NAME}"

echo "Done! DMG created at ${DMG_NAME}"
