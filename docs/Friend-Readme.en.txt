UnplugCue 2.2.0 (build 21)
Author and maintainer: randymu

DOCK AND QUITTING
UnplugCue appears in the Dock while running. Closing its window leaves the app running; click its Dock icon to reopen the window. Choose Quit from the app menu, the Dock context menu, or press Command+Q to exit completely. The menu-bar status icon remains available.

LANGUAGE
The interface follows macOS preferred languages: English or Simplified Chinese, with English fallback. Restart after changing system/per-app language. Documentation: https://github.com/randymu/unplugcue .
Controls: Check open files; Safely unmount drive; Settings; Quit. About and View license are in the top UnplugCue menu; User guide is in the Help menu. You can also open Help, License & About (including the Explain simply plain-language toggle) or the circular Settings button from the bottom-left tray in the main window, or use the “More” drawer in the menu-bar status popover. These entries open local documents bundled inside the app and work after the DMG is ejected.

REQUIREMENTS AND INSTALLATION
macOS 14+. Universal Apple Silicon/Intel binary. Intel hardware and every supported macOS version have not been tested. No Xcode or extra dependencies are needed to run.
Open the DMG and drag UnplugCue.app onto the Applications shortcut. Quit running copies before replacing an older installation. Eject the DMG when copying has finished, then open UnplugCue from Applications. A ZIP, when provided, can be extracted and installed by dragging the app into Applications too. The app is ad-hoc signed without Apple Developer identity verification or notarization. macOS may block launch; after checking the source, review this app in System Settings > Privacy & Security. Do not disable global protections. Stop and report damage or malware warnings instead of blindly bypassing them.
Notifications are optional. Normal use does not require an administrator password, Full Disk Access, or Accessibility permission.

USE AND SAFETY
Wait for copying/backups to finish. Inspect open files if needed, confirm a normal unmount of the entire physical drive, and wait for the current result/reminder. All volumes on that physical drive are included. No forced unmounts, termination of other apps, formatting, health checks, or power control are performed.
SSD reminders are immediate by default; HDD/unknown types wait after unmounting (60 seconds by default, customizable from 5 to 600 seconds in Settings), configurable per drive. The delay does not detect spindle stop.
Do not unplug, swap, or remount during an operation. Remounting requires a fresh unmount; do not rely on an old notification. Open-file results may be incomplete. macOS decides the final unmount result. A timeout is uncertain: wait and verify in Disk Utility; do not immediately retry or cut power.
Internal drives, disk images and network volumes are excluded; the running system's external drive is protected. Multi-store APFS and Apple software RAID are not supported. Start with a backed-up, non-critical drive and retain independent backups.

PRIVACY AND REMOVAL
No automatic networking, telemetry, accounts, updates, background services or login items. Reminder settings, app appearance, and Dock icon choices use ~/Library/Application Support/UnplugCue/preferences.json; older versions may retain target.json/target-8t.json. Manually exported diagnostics may contain names, UUIDs and paths; review before sharing.
Quit and remove UnplugCue.app. If no longer needed, remove ~/Library/Application Support/UnplugCue/ and ~/Library/Preferences/com.randymu.UnplugCue.plist. This resets the current version’s preferences. macOS-managed records may remain.

LICENSE AND FEEDBACK
Free use, modification and free sharing, including use at work. No unauthorized sale, paid distribution or inclusion in paid products. Retain attribution/license and mark modified distributions. Read the complete English LICENSE.txt beside this file or choose View license in the UnplugCue menu. It includes a Chinese explanatory summary. A separate Chinese summary is also included in the documentation folder. The license is source-available, not OSI open source.
Report issues in English or Chinese at https://github.com/randymu/unplugcue/issues . Redact personal data. Spare-time maintenance; prompt replies are not guaranteed.

VERIFICATION
51 automated tests passed, including localization parity, isolated settings migration, 5–600s delay clamping, UTF-8/escaped lsof path decoding, and all 12 decoupled appearance/icon combinations. Universal builds, strict signature verification, live external-drive read-only discovery/occupancy checks, and DMG checksum verification passed. Busy write-load unmounts, replacement of an actual legacy installation, Intel hardware, and Apple notarization remain unverified. Temporary signing is not notarization or a zero-risk guarantee.

2.2.0 upgrade: the app identifier is now com.randymu.UnplugCue; notification permission may need to be granted again. Earlier reminder settings are imported once. Old files remain for rollback and are no longer updated. Old macOS notification/window/log records are not automatically erased.
