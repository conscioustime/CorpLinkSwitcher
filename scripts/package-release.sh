#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-}"

if [[ -z "${VERSION}" ]]; then
  echo "用法: $0 <version>"
  echo "示例: $0 v1.0.0"
  exit 1
fi

APP_NAME="CorpLinkSwitcher.app"
DIST_DIR="${ROOT_DIR}/dist"
RELEASE_DIR="${DIST_DIR}/release"
STAGE_DIR="${RELEASE_DIR}/CorpLinkSwitcher-${VERSION}"
ZIP_NAME="CorpLinkSwitcher-${VERSION}-macos.zip"
DMG_STAGE_DIR="${RELEASE_DIR}/CorpLinkSwitcher-${VERSION}-dmg"
DMG_NAME="CorpLinkSwitcher-${VERSION}-macos.dmg"
VOL_NAME="CorpLinkSwitcher ${VERSION}"

"${ROOT_DIR}/scripts/build-app.sh"

mkdir -p "${RELEASE_DIR}"
rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}"

cp -R "${DIST_DIR}/${APP_NAME}" "${STAGE_DIR}/${APP_NAME}"
cp "${ROOT_DIR}/README.md" "${STAGE_DIR}/README.md"

if [[ -f "${ROOT_DIR}/docs/RELEASE_NOTES_TEMPLATE.md" ]]; then
  cp "${ROOT_DIR}/docs/RELEASE_NOTES_TEMPLATE.md" "${STAGE_DIR}/RELEASE_NOTES_TEMPLATE.md"
fi

rm -rf "${DMG_STAGE_DIR}"
mkdir -p "${DMG_STAGE_DIR}"
cp -R "${DIST_DIR}/${APP_NAME}" "${DMG_STAGE_DIR}/${APP_NAME}"
ln -s /Applications "${DMG_STAGE_DIR}/Applications"

(
  cd "${RELEASE_DIR}"
  rm -f "${ZIP_NAME}" "${ZIP_NAME}.sha256" "${DMG_NAME}" "${DMG_NAME}.sha256"
  zip -qry "${ZIP_NAME}" "CorpLinkSwitcher-${VERSION}"
  shasum -a 256 "${ZIP_NAME}" > "${ZIP_NAME}.sha256"
  hdiutil create -volname "${VOL_NAME}" -srcfolder "${DMG_STAGE_DIR}" -format UDZO -ov "${DMG_NAME}" >/dev/null
  shasum -a 256 "${DMG_NAME}" > "${DMG_NAME}.sha256"
)

rm -rf "${STAGE_DIR}" "${DMG_STAGE_DIR}"

echo "打包完成:"
echo "  ${RELEASE_DIR}/${ZIP_NAME}"
echo "  ${RELEASE_DIR}/${ZIP_NAME}.sha256"
echo "  ${RELEASE_DIR}/${DMG_NAME}"
echo "  ${RELEASE_DIR}/${DMG_NAME}.sha256"
