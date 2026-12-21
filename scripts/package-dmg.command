#!/bin/zsh
set -euo pipefail
ROOT_DIR="${0:A:h:h}"
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export CLANG_MODULE_CACHE_PATH="${ROOT_DIR}/.build/ModuleCache"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${ROOT_DIR}/Resources/Info.plist")"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${ROOT_DIR}/Resources/Info.plist")"
APP="${ROOT_DIR}/Distribution/UnplugCue-${VERSION}-macOS-universal/UnplugCue.app"
DMG="${ROOT_DIR}/Distribution/UnplugCue-${VERSION}-build${BUILD}-macOS-universal.dmg"
DMG_PYTHON="${UNPLUGCUE_DMG_PYTHON:-${ROOT_DIR}/.build/dmg-tools/bin/python}"
WORK="${ROOT_DIR}/.build/dmg-${VERSION}-${BUILD}"
DOCUMENTS="${WORK}/使用说明与许可 · Guide & License"
[[ -d "${APP}" ]] || { print "Build the app with package-share.command first."; exit 1; }
[[ -x "${DMG_PYTHON}" ]] || { print "Create a virtual environment and install scripts/dmg-requirements.txt; set UNPLUGCUE_DMG_PYTHON."; exit 1; }
[[ ! -e "${DMG}" ]] || { print "DMG already exists: ${DMG}"; exit 1; }
codesign --verify --deep --strict "${APP}"
mkdir -p "${WORK}"
zsh "${ROOT_DIR}/scripts/copy-bundled-docs.command" "${DOCUMENTS}"
swiftc "${ROOT_DIR}/scripts/generate-dmg-background.swift" -o "${WORK}/draw-background"
"${WORK}/draw-background" "${WORK}"
"${DMG_PYTHON}" -m dmgbuild -s "${ROOT_DIR}/scripts/dmg-settings.py" \
  -D "app=${APP}" -D "documents=${DOCUMENTS}" -D "icon=${ROOT_DIR}/Resources/AppIcon.icns" \
  -D "background=${WORK}/Installer.png" "UnplugCue ${VERSION}" "${DMG}"
hdiutil verify "${DMG}"
shasum -a 256 "${DMG}"
print "Created: ${DMG}"
