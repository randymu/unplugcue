# Changelog

**English** | [简体中文](CHANGELOG.zh-CN.md)

## 2.2.0 — 2026-12-21 (build 21)

- **UTF-8 `lsof` filename decoding & CLI diagnostics fix (build 21)**: Decode `lsof` `\xHH` UTF-8 byte sequences and `\\` / `\n` / `\r` / `\t` escapes in `OccupancyParser` so non-ASCII Chinese folder and file names (as well as non-ASCII volume mount points) display cleanly instead of escaped hex bytes; run `--diagnostics` before the GUI single-instance guard so headless diagnostics export works even while UnplugCue is open.
- **Ultra-clean main window & bottom-left utility tray (build 20)**: Remove the sidebar logo and repeated `UnplugCue` header text from the main window and empty state; turn the bottom-left control into a compact tray pairing **Help & More** with a **Settings** button.
- **Settings sheet & custom delay / appearance / icon controls (build 20)**:
  - Customize the power-off reminder countdown (`5–600s`, default `60s`) with a centered numeric input, `−/+` steppers, and `30s/60s/90s/120s` presets; countdown rings and drive banners update dynamically.
  - Switch **App appearance** (`System` / `Light` / `Dark`) independently for windows, sheets, and the menu-bar popover.
  - Pick from 4 geometric **Dock icon** styles (including 3 dark variants) with an optional **Follow macOS appearance** switch reading macOS global Light/Dark mode directly.
- **Plain-language guide toggle (build 19)**: Split the **Help & More → User Guide** bottom row into **Explain simply / Standard steps** and **Open offline guide** pills for instant 3-point plain-language explanations.
- **Full Dark Mode & edge-to-edge sidebar (build 18)**: Add full macOS Dark Mode palette support and extend the dark left sidebar edge-to-edge behind the top-left traffic lights.
- **Unified component geometry (build 17)**: Align sheet widths, button heights, status capsules, and grid rows across English and Simplified Chinese.

### Earlier 2.2.0 builds (builds 10–16)

- Build 16 (2026-12-18): Redesign the main window, sheets, and menu-bar popover in a rounded Bento visual style with coral accent controls, session-grouped drive sidebar, collapsible menu-bar **More** drawer, and standalone **Open-file results** sheet.
- Build 14: center the empty-drive and loading states horizontally and vertically in the available content area for both English and Chinese.
- Build 13: run as a regular Dock app, reopen the closed main window by clicking its Dock icon, and remove the DMG background arrow.
- Build 12: add a bilingual drag-to-Applications DMG and embed guides and licenses inside the app.
- Build 11: use the U-shaped cable app icon consistently in the main-window header.
- Build 10: add English and Simplified Chinese localization following macOS preferred languages; rename package, targets, executable, bundle ID (`com.randymu.UnplugCue`), diagnostics, and `preferences.json` with one-time migration from `LaCieSafeOff`.

## 2.1.1 — 2026-11-05 (build 9, pre-release)

- Align the top of the U-shaped icon's left tip and right cue dot; adjust connector spacing.
- Add randymu attribution, compiled author information, and an About window.
- Add a custom license allowing free use, modification, and free sharing, including use at work; prohibit unauthorized sale, paid distribution, and inclusion in paid products.
- Include the complete license inside the app and ZIP.
- Prepare English and Chinese public documentation and download instructions; the app UI remains primarily Simplified Chinese. No executable behavior changes for this documentation update.

## 2.1.0 — internal test build (build 8)

- Rename the public app to UnplugCue.
- Replace the SF Symbols-based app icon with independent geometric cable artwork.
- Retain legacy app identifiers, executable name, and preference paths.
- Leave drive discovery and unmount logic unchanged. See [test coverage](docs/TESTING.md).

## 2.0.1 — 2026-11-04 (private sharing build 7)

- Revoke old safe-to-disconnect status and reminders when device reads fail.
- Strengthen connection identity, full physical-partition fingerprints, and APFS topology checks; stop on incomplete data.
- Preserve open-file inspection warnings and improve unusual filename parsing.
- Treat unmount timeouts as uncertain and pause further requests in that app run.

34 mock tests, dual-architecture builds, extraction, signature integrity, and startup checks passed. That review did not test real unmounts or busy writes. Intel was not tested on hardware; the app was not notarized.

A complete public history for earlier versions is unavailable; no history is invented here.
