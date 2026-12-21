#!/bin/zsh
set -euo pipefail

if pgrep -x UnplugCue >/dev/null; then
  echo "Please quit UnplugCue before removing it."
  exit 1
fi
rm -rf "${HOME}/Applications/UnplugCue.app"
rm -rf "${HOME}/Library/Application Support/UnplugCue"
defaults delete com.randymu.UnplugCue 2>/dev/null || true

echo "UnplugCue app and its current settings have been removed. Older-version backups and macOS-managed records may remain."
