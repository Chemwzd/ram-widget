#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="RAMWidget.app"
EXECUTABLE_NAME="${APP_NAME%.app}"
BUILD_DIR="${ROOT_DIR}/build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}"
STAGE_DIR="$(mktemp -d)"
STAGE_BUNDLE="${STAGE_DIR}/${APP_NAME}"
INSTALL=false

cleanup() {
  rm -rf "${STAGE_DIR}"
}
trap cleanup EXIT

if [[ "${1:-}" == "--install" ]]; then
  INSTALL=true
fi

echo "==> Building ${APP_NAME}..."
COMMIT_SHA="${RAMWIDGET_COMMIT:-$(git -C "${ROOT_DIR}" rev-parse HEAD 2>/dev/null || echo "")}"
mkdir -p "${STAGE_BUNDLE}/Contents/MacOS" "${STAGE_BUNDLE}/Contents/Resources"

cat > "${STAGE_BUNDLE}/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>io.github.chemwzd.ram-widget</string>
    <key>CFBundleName</key>
    <string>${EXECUTABLE_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>RAM Widget</string>
    <key>CFBundleExecutable</key>
    <string>${EXECUTABLE_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.2.2</string>
    <key>CFBundleVersion</key>
    <string>5</string>
    <key>RAMWidgetCommit</key>
    <string>${COMMIT_SHA}</string>
    <key>LSUIElement</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

swiftc -swift-version 5 -O \
  -framework AppKit \
  -framework SwiftUI \
  -framework Foundation \
  -framework CoreGraphics \
  -framework IOKit \
  -framework UniformTypeIdentifiers \
  "${ROOT_DIR}/Sources/main.swift" \
  -o "${STAGE_BUNDLE}/Contents/MacOS/${EXECUTABLE_NAME}"

# Sign in a temp directory so Finder/iCloud xattrs do not break codesign
xattr -cr "${STAGE_BUNDLE}" 2>/dev/null || true
codesign --force --sign - "${STAGE_BUNDLE}"
if ! codesign --verify --strict "${STAGE_BUNDLE}"; then
  echo "Error: codesign verification failed for ${STAGE_BUNDLE}" >&2
  exit 1
fi

mkdir -p "${BUILD_DIR}"
rm -rf "${APP_BUNDLE}"
ditto --norsrc "${STAGE_BUNDLE}" "${APP_BUNDLE}"

echo "==> Built: ${APP_BUNDLE}"

if [[ "${INSTALL}" == "true" ]]; then
  INSTALL_DIR="${HOME}/Applications"
  mkdir -p "${INSTALL_DIR}"
  killall "${EXECUTABLE_NAME}" 2>/dev/null || true
  rm -rf "${INSTALL_DIR}/${APP_NAME}"
  ditto --norsrc "${STAGE_BUNDLE}" "${INSTALL_DIR}/${APP_NAME}"
  xattr -cr "${INSTALL_DIR}/${APP_NAME}" 2>/dev/null || true
  codesign --force --sign - "${INSTALL_DIR}/${APP_NAME}"
  if ! codesign --verify --strict "${INSTALL_DIR}/${APP_NAME}"; then
    echo "Error: codesign verification failed for ${INSTALL_DIR}/${APP_NAME}" >&2
    exit 1
  fi
  echo "==> Installed: ${INSTALL_DIR}/${APP_NAME}"
  echo "    Launch with: open \"${INSTALL_DIR}/${APP_NAME}\""
fi
