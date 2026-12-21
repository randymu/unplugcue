# Test coverage and known limitations

**English** | [简体中文](TESTING.zh-CN.md)

## Build 21 verification & live drive checks — 2026-12-21

Across builds 17–21 (culminating in **build 21**), UnplugCue unified component styling, added full Light/Dark Mode support with an edge-to-edge sidebar, added an in-place **Explain simply / Standard steps** toggle in **Help & More → User Guide** (`build 19`), removed the sidebar logo and `UnplugCue` header text from the main window, paired **Help & More** with a **Settings** button at the bottom-left and added the **Settings** sheet (`build 20`), and fixed UTF-8 `lsof` path decoding plus headless CLI `--diagnostics` execution while the GUI app is running (`build 21`).

On the final **build 21** source, `scripts/test.command` passed all **51 automated tests with 0 failures** (`AppModelTests` 11, `DiskInventoryTests` 20, `LocalizationTests` 3, `OccupancyParserTests` 4—including `\xHH` UTF-8 Chinese/emoji bytes and `\\`/`\n` `lsof` escape decoding, and `PreferencesStoreTests` 13—covering backward-compatible v1 `preferences.json` decoding, `5–600s` delay clamping, and all 12 decoupled `macOS system appearance × App appearance × Dock icon auto/fixed` combinations), with both English and Simplified Chinese localization tables passing key and format-placeholder parity checks.

Live read-only & non-destructive external drive verification on **MacBookPro18,2 (`Apple M1 Max`, `macOS 26.6.2 (25G83)`)** with a connected **2.0 TB `LaCie Rugged USB-C Media` (`disk4`, `USB`, single `Journaled HFS+` volume)**:
- Verified **build 21** `--diagnostics` exports valid device JSON cleanly even while the GUI copy of UnplugCue is already running (`1` external drive detected; internal SSD and system volumes excluded; UUID, physical fingerprint, and registry identity valid).
- Confirmed empirically on macOS `lsof` that non-ASCII UTF-8 paths emit `\xHH` escapes and `\\` / `\n` / `\r` / `\t` tokens; verified `OccupancyParser` decodes them properly without changing the running external drive.
- User real-use screenshots on build 20 confirmed: ready state, busy-process detection banner, macOS unmount refusal with automatic follow-up inspection (without forcing unmount or killing apps), zero-process recheck, and the Settings sheet. See the [screenshot walkthrough](SCREENSHOTS.md).

Universal `arm64` and `x86_64` Release builds, strict signature verification (`codesign --verify --deep --strict`), ZIP packaging, and `hdiutil verify` DMG checksum validation passed (`SHA256SUMS`, `SOURCE-SHA256SUMS.txt`, and `BUILD-INFO.json` are attached to the GitHub Release).

Remaining manual & hardware verification scope: interactive busy-write unmount conflicts and remount invalidation logs on a backed-up test drive, multi-volume physical drives, Intel Mac hardware testing, and Apple notarization.

## Build 16 verification and real-use screenshots — 2026-12-18

randymu installed and ran UnplugCue 2.2.0 (build 16) locally and supplied five unedited screenshots of the Simplified Chinese interface covering: empty state (no external drives), `LaCie 2T` mounted/ready state, zero-process open-file check results, post-unmount 60-second reminder countdown (`45s` remaining under the **Safely unmounted** sidebar group), and final green **Safely unmounted / Safe to unplug** completion. See the [captioned walkthrough](SCREENSHOTS.md).

On the final build 16 source, `scripts/test.command` passed all **47 automated tests with 0 failures**, and both English and Simplified Chinese localization tables (163 keys each) passed parity and source-reference checks. Both `arm64` and `x86_64` Release builds succeeded cleanly; strict signature verification (`codesign --verify --deep --strict`), bundle metadata (`2.2.0` / `16`, `LSUIElement = false`), resource inclusion, ZIP checksum, and `hdiutil verify` DMG checksum validation passed. Window framing and layout were verified both offline and visually in the supplied macOS screenshots.

Items still unverified or pending separate capture in build 16: populated open-file sheet rows on a live busy drive, unmount failure/timeout handling, physical cable unplug moving an item into **Disconnected** and clearing on quit, English UI captures of build 16, menu-bar popover checks, Intel Mac hardware testing, and Apple notarization.

## Historical record: earlier development screenshots — 2026-11-11

randymu previously supplied four screenshots of an earlier 2.2.0 development layout (replaced in `docs/images/` and `SCREENSHOTS.md` by the build 16 captures above). They showed two mounted USB drives, the whole-drive confirmation dialog, an app-reported unmounted state with a 55-second reminder countdown, and both drives reporting safely unmounted.

Visible devices are `LaCie 2T` (2 TB, media type unknown) and `WERD 2T` (1.92 TB, SSD). This is user-supplied evidence of the displayed workflow, not an unmount test performed by the assistant. The exact app version/build, Mac model, macOS version and enclosure details are not established by the images. They do not establish physical disconnection, spindle stop, busy/failure behavior, remount invalidation or notification delivery. The historical checks below retain their original scope; the published 2.1.1 release is not represented by these development screenshots.

## Build 14 verification — 2026-11-07

The actual MainView was rendered offscreen in English and Simplified Chinese across normal, widescreen, and tall portrait window proportions. All six previews were visually checked, confirming that the empty-state group centers both horizontally and vertically inside the content area rather than staying pinned to a top offset. This verifies the shared responsive layout for both languages; it was not an interactive mouse-resize session. The empty view fills the content area outside ScrollView with centered multiline text, while the existing populated-drive scrolling path is retained.

47 automated tests and dual-architecture builds passed on build 14. The DMG passed image verification. A copied app passed strict signature verification; build number 14, regular-app Dock flag, executable bytes, Applications shortcut and all four embedded document copies were checked. The verification image was automatically ejected. The preview helper ran with monitoring and notifications disabled and separate unused settings; it did not discover or unmount disks, modify user language preferences or leave a desktop preview app running. The installed app was not replaced.

## Previous verification record: build 13 — 2026-11-06

47 automated tests passed on the final build 13 source, and both architectures built successfully. LSUIElement is false and a read-only NSRunningApplication check confirmed the running preview has regular activation policy, the system mode that shows an app in the Dock. The native Dock panel itself could not be controlled by the UI tool (timeout); Dock icon/context-menu clicks were not directly exercised. Closing the main window and performing the system reopen action restored the window. Quit from the standard app menu stopped the preview; a final process check found no UnplugCue processes left running.

The new DMG passed hdiutil verification and its actual Finder window was visually checked: bilingual installation text is preserved and the orange background arrow is absent. An app copied from this DMG passed strict signature verification; build number 13, regular-app flag, executable bytes, Applications symlink and all four embedded document copies were checked. The image was ejected after testing. Existing installed application files were not replaced, and no user drive was unmounted. Signing/notarization and hardware limitations below remain applicable.

## Previous verification record: build 12 — 2026-11-06

47 automated tests passed on build 12; the English/Chinese tables now contain 104 messages. Both architectures built successfully. The compressed read-only DMG passed hdiutil verification, and its Finder drag-install layout was visually checked. The Applications symlink points to /Applications. The four documentation files are also embedded in the app and match their sources.

The app was copied from the final DMG to a clean test directory and passed strict ad-hoc signature integrity verification. After ejecting the DMG, Help → User guide opened the Chinese guide inside that copy; UnplugCue → View license opened its full license. The main-window footer has no help/license/About buttons. The status-bar popover commands are implemented but were not manually exercised. New English menu strings are covered by resource tests; this review did not switch the UI to English again.

The final DMG does not set hidden-extension Finder flags on the signed app: testing found those flags caused a signature error after copying. It was rebuilt without them and the copied app then passed. No user Finder preferences were changed. Only this installation image was ejected, and no user drive was unmounted. Installed app files were not replaced. Apple notarization, real-drive unmount/busy writes, real upgrade preference retention, notification delivery and Intel hardware remain unverified.

## Previous verification record (build 11)

UnplugCue 2.2.0 local preview, build 11. Record date: 2026-11-05.

| Check | Result |
|---|---|
| 47 automated tests | Passed on build 10; not rerun for the build 11 header-image-only fix: 34 existing disk/model/parser tests, 3 localization tests, 10 settings migration tests |
| Both language tables | 100 messages; matching keys, format placeholders and translated results verified |
| System language selection | Chinese variants, English variants, preference order and unsupported-language fallback tested |
| Settings migration | Old choices, UUID normalization, one-time migration, new-file precedence, corrupt/future formats, write failures and model safeguards tested in isolated temporary directories |
| Apple Silicon / Intel build | Universal binary built; arm64 and x86_64 included |
| Packaged Chinese UI | Main window, About/version/author/license access and duplicate-copy warning checked |
| English UI with an attached SSD | Checked on macOS 26.6.2 / arm64 after the user selected English: main window, one-volume SSD card, volume disclosure, empty open-file results, unmount confirmation and Cancel, About and app menu, diagnostic save panel and Cancel. No clipping or untranslated app text observed at the current window size. |
| Menu-bar status popover | Not manually checked; the UI tool timed out accessing the status-bar surface |
| Real-drive unmounts, busy writes, hot-swap races | Not performed in this review |
| Installed preview | `/Applications/UnplugCue.app` reports 2.2.0 (10) at the earlier English UI review, com.randymu.UnplugCue; executable SHA256 matches the build 10 preview at that review. Real upgrade preference retention is not manually verified. |
| Intel hardware and every macOS 14+ version | Not tested |

The minimum deployment target is macOS 14. Successful tests/builds do not establish compatibility with every enclosure, filesystem or system version. The core drive discovery and normal-unmount algorithm was not changed; generated messages are now localized. No spindle-stop detection or replacement for backups is provided.

## Pending manual acceptance

- English status-bar popover, notifications, populated open-file results, failure states and smaller-window layouts. Main window and common dialogs have now been checked.
- Real upgrade with existing per-drive settings and notification permission for the new bundle identifier.
- With a backed-up, non-critical drive: record app/hardware/system details for a repeatable normal-unmount check, busy/failure handling and remount invalidation. The November 11 user screenshots show app-reported successful unmounts; confirmation cancellation was checked in the earlier assistant review without requesting an actual unmount.
- Intel Mac and other supported macOS versions.

Record hardware, macOS, app version, enclosure/interface and results. Do not force unplug to simulate errors. A timeout is uncertain; wait and check Disk Utility.

Build 11: Apple Silicon/Intel builds and ad-hoc signature verification passed. The packaged English main-window header was visually checked with the SSD mounted and now shows the U-shaped cable app icon. No unmount was performed. Installed build 10 was not replaced automatically.
