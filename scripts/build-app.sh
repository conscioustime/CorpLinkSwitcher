#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="CorpLinkSwitcher.app"
DIST_DIR="${ROOT_DIR}/dist"
APP_PATH="${DIST_DIR}/${APP_NAME}"

SRC_APPLESCRIPT="${ROOT_DIR}/src/corplink-toggle.applescript"
SRC_SHELL="${ROOT_DIR}/src/corplink-toggle.sh"
ICON_FILE="${ROOT_DIR}/assets/corplink-icon-tweaked.icns"

mkdir -p "${DIST_DIR}"
rm -rf "${APP_PATH}"

osacompile -o "${APP_PATH}" "${SRC_APPLESCRIPT}"

cp "${SRC_SHELL}" "${APP_PATH}/Contents/Resources/corplink-toggle.sh"
chmod +x "${APP_PATH}/Contents/Resources/corplink-toggle.sh"

if [[ -f "${ICON_FILE}" ]]; then
  cp "${ICON_FILE}" "${APP_PATH}/Contents/Resources/applet.icns"
fi

/usr/libexec/PlistBuddy -c "Set :CFBundleName CorpLinkSwitcher" "${APP_PATH}/Contents/Info.plist"
(
  /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName CorpLinkSwitcher" "${APP_PATH}/Contents/Info.plist" \
    || /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string CorpLinkSwitcher" "${APP_PATH}/Contents/Info.plist"
) >/dev/null 2>&1
(
  /usr/libexec/PlistBuddy -c "Set :LSUIElement true" "${APP_PATH}/Contents/Info.plist" \
    || /usr/libexec/PlistBuddy -c "Add :LSUIElement bool true" "${APP_PATH}/Contents/Info.plist"
) >/dev/null 2>&1

touch "${APP_PATH}"
echo "构建完成: ${APP_PATH}"
