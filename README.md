# UnplugCue

**English** | [简体中文](README.zh-CN.md)

<img src="Resources/AppIcon-1024.png" width="112" alt="UnplugCue app icon">

Check open files before unmounting an external drive, then get an optional reminder to unplug it or turn off its enclosure. Formerly LaCie Safe Off; works with USB, Thunderbolt, and other external physical drives regardless of brand.

**[Download Releases](https://github.com/randymu/unplugcue/releases)** · [Screenshot Walkthrough](docs/SCREENSHOTS.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/randymu/unplugcue/issues)

macOS 14+ · Apple Silicon / Intel universal build · No Xcode needed to run.

**Current version: 2.2.0 (build 21).** Automatically follows macOS preferred languages (English and Simplified Chinese, falling back to English). Restart after changing system or per-app language.

This release is distributed with ad-hoc signing only (not Apple-notarized). Automated tests, universal builds, and packaging verification passed; Intel hardware and every macOS/enclosure combination remain unverified.

## Features

- **Discover external physical drives** over USB, Thunderbolt, and other interfaces while excluding internal disks, network shares, disk images, and any external drive hosting the running macOS system.
- **Session-grouped sidebar** organizing drives into **Connected**, **Safely unmounted**, and **Disconnected** (session history cleared when you quit the app).
- **Open-file inspection** showing applications and background services using a drive, with a clean detail sheet and a **Check open files again** re-scan action—apps are never force-quit.
- **Normal whole-drive unmounting** of all volumes on the selected physical drive after explicit confirmation. Force mode is never used.
- **Customizable power-off reminder buffer** saved per drive (immediate by default for SSDs; waits for HDDs or unknown types—60 seconds by default, configurable between 5 and 600 seconds in Settings). The timer is a power-off reminder only, not spindle-stop sensing, and UnplugCue never cuts drive power.
- **Ultra-clean Light & Dark interface** omitting redundant app logo/title headers from the main window, paired with a compact bottom-left tray for **Help & More** (featuring a side-by-side **Explain simply / Standard steps** plain-language toggle and offline docs) and a **Settings** button.
- **Customizable appearance & 4 Dock icon styles**: choose **System**, **Light**, or **Dark** app appearance independently of **Dock icon** selection across 4 geometric icon styles.
- **Dock & menu bar support** with a regular Dock icon (click to reopen the main window) and a compact menu-bar status popover with a collapsible **More** drawer.

## Screenshots

Real-use captures of the **2.2.0 (build 20)** Simplified Chinese interface (mounted drive, open-file inspection, unmount refusal, and Settings) alongside **2.2.0 (build 16)** baseline captures (empty state, countdown, completion) supplied by **randymu**:

![UnplugCue showing a mounted external USB drive with per-drive 60-second reminder toggle](docs/images/02-mounted-drive.zh-CN.jpg)

**Mounted → Busy / Refused / Zero open files → Settings → Countdown → Safely unmounted.** See all annotated states in the [full screenshot walkthrough](docs/SCREENSHOTS.md).

## Install

1. Open the **[Releases](https://github.com/randymu/unplugcue/releases)** page and download either:
   - **`UnplugCue-2.2.0-build21-macOS-universal.dmg`** (recommended drag-to-Applications installer with bundled offline docs), or
   - **`UnplugCue-2.2.0-macOS-universal.zip`**.
   *(The automatically generated **Source code** archives are not app installers.)*
2. Drag **`UnplugCue.app`** into **Applications**. Quit any older running copy before replacing it, eject the DMG, and launch from Applications.
3. Because the app is ad-hoc signed without Apple notarization, macOS may block the first launch. After verifying the download source, review the app in **System Settings → Privacy & Security** rather than disabling global system protections. If macOS warns about damage or malware, stop and report it instead of bypassing the check.

Notifications are optional and can be denied without affecting in-window operation. Normal use requires no administrator password, Full Disk Access, or Accessibility permission.

## Use

Save your work and wait for file copies or backups to finish → select a drive → check open files if desired → click **Safely unmount drive** and confirm → wait for completion and any optional reminder.

Whole-drive unmounts cover all volumes on that physical device. Never unplug, swap, or remount during an operation. If a drive remounts, unmount it again rather than relying on an earlier notification.

## Scope and limitations

- Internal drives, network volumes, disk images, multi-physical-store APFS containers, Apple software RAID, and the running system's external disk are excluded or blocked. Incomplete device/topology information disables operations.
- Open-file results are advisory and may be incomplete due to macOS permissions; macOS decides whether unmounting is allowed.
- An unmount timeout indicates an uncertain outcome. Wait and verify status in Disk Utility before unplugging or powering down.

See [safety notes](docs/SAFETY.md), [privacy notice](docs/PRIVACY.md), [test coverage](docs/TESTING.md), and [uninstall instructions](docs/UNINSTALL.md). Start with a backed-up, non-critical drive; this tool does not replace backups.

## Feedback and maintenance

English and Chinese reports are welcome in [Issues](https://github.com/randymu/unplugcue/issues). Include app version/build, macOS version, chip, enclosure/drive details, reproduction steps, and actual errors. Remove private paths, UUIDs, serial numbers, and sensitive filenames before sharing screenshots or diagnostics.

Maintained by **randymu** in spare time; prompt replies and feature delivery are not guaranteed. See [contribution guidance](CONTRIBUTING.md).

## Development and license

See [build instructions](docs/DEVELOPMENT.md). Swift 6, SwiftUI/AppKit, macOS 14+ target, zero third-party Swift Package dependencies. Bundle identifier is `com.randymu.UnplugCue`, with a one-time read-only migration adapter for earlier `LaCieSafeOff` reminder settings.

Licensed under the [UnplugCue Free Use and Non-Sale License 1.0](LICENSE): free use, study, modification, building, and free sharing—including internal use at work—with no unauthorized sale, paid distribution, or inclusion in paid products or services. Retain attribution and license notices and mark modified copies.

This is source-available software with restrictions, not OSI-defined open source. The English `LICENSE` is authoritative; a [Chinese explanation](LICENSE.zh-CN.md) is available.
