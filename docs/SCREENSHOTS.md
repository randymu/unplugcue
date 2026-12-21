# UnplugCue in use

**English** | [简体中文](SCREENSHOTS.zh-CN.md) · [Back to project](../README.md)

Unedited Simplified Chinese captures supplied by **randymu**, combining **2.2.0 (build 20)** real-use captures (mounted ready state, open-file detection, unmount refusal, and Settings) with **2.2.0 (build 16)** baseline captures (empty state, countdown, completion). UnplugCue switches automatically between English and Simplified Chinese based on macOS preferred languages. *(Dark Mode and the plain-language User Guide toggle are omitted here for brevity.)*

---

## 1. Empty state (no external drives · build 16 baseline)

![UnplugCue empty state when no external physical drives are connected](images/01-empty-state.zh-CN.jpg)

When no eligible external physical drive is attached, the centered card explains that internal drives, network shares, and disk images are excluded. *(Build 20+ further simplified the main window by removing the sidebar logo/title and pairing **Help & More** with a **Settings** button at the bottom-left.)*

---

## 2. Connected / Mounted (ready state · build 20)

![LaCie 2T mounted and ready in UnplugCue build 20 with clean sidebar and bottom-left Help & Settings tray](images/02-mounted-drive.zh-CN.jpg)

Mounted drives appear under **Connected** (已连接) in the dark sidebar without redundant branding. The card displays capacity (`2 TB`), media type, bus (`USB`), device node (`disk4`), a **Ready** (随时可卸载) capsule, volume disclosure (`Volumes on this drive: 1`), and the per-drive reminder toggle (**Power-off reminder only, not spindle detection**). **Help & More** and **Settings** sit together in the bottom-left tray.

---

## 3. Open-file check · 1 process detected (build 20)

![Open-file check results showing 1 process using the external drive](images/06-busy-detected.zh-CN.jpg)

When active processes hold open files on the drive, the status updates to **Apps open** (`发现 1 项占用`) and the dark spotlight bar reports how many processes are using the drive with a **View details** (查看详情) sheet button. Apps are never force-quit; after closing occupying apps manually, click **Check open files again** (重新检查占用).

---

## 4. Unmount refused by macOS (build 20)

![UnplugCue reporting that macOS did not complete the unmount when an app is actively using the drive](images/07-unmount-refused.zh-CN.jpg)

If an app prevents normal unmounting, UnplugCue stops immediately without forcing unmount, displays **macOS did not complete the unmount** (`macOS 未完成卸载`), and automatically re-scans open files so you can inspect details and resolve the busy app safely.

---

## 5. Open-file check complete (no processes found · build 20)

![Open-file check banner and sheet showing zero processes holding files](images/03-open-file-check.zh-CN.jpg)

![Occupancy details sheet showing 0 apps and 0 system services](images/08-occupancy-sheet-clear.zh-CN.jpg)

After closing the occupying app and clicking **Check open files again**, both the spotlight bar and the details sheet confirm that no open-file processes were found (`0 个应用 · 0 项系统服务`), noting that brief activity or permission-hidden processes cannot be guaranteed absent.

---

## 6. Settings (build 20)

![UnplugCue Settings sheet showing customizable reminder seconds, App appearance, and 4 Dock icon styles](images/09-settings.zh-CN.jpg)

Clicking the bottom-left **Settings** gear button opens the unified Settings sheet:
- **Power-off reminder delay**: customizable from `5` to `600` seconds (default `60s`) via numeric input, steppers, or quick presets.
- **App appearance**: **System**, **Light**, or **Dark** UI mode.
- **Dock icon**: choose from 4 geometric icon styles, with an independent **Follow macOS appearance** toggle for separate light/dark system slots.

---

## 7. Unmounted · reminder countdown (build 16 baseline)

![LaCie 2T unmounted with 45 seconds remaining on its reminder ring under Safely Unmounted](images/04-reminder-countdown.zh-CN.jpg)

Once whole-drive unmounting succeeds with the reminder buffer enabled, the drive moves into **Safely unmounted** (已安全卸载) with an active countdown ring (`45s`). Action buttons lock during the buffer to prevent accidental clicks.

---

## 8. Safely unmounted (ready to unplug · build 16 baseline)

![LaCie 2T safely unmounted with green checkmark and dark Safe to unplug capsule](images/05-unmount-complete.zh-CN.jpg)

When the buffer completes, the card turns green with **Safe to unplug** (可安全断开), prompting you to power down the enclosure or unplug the cable. Unplugging moves the record to **Disconnected** for the current session only (cleared on quit).

---

See [test coverage](TESTING.md) for verification scope and remaining checks.
