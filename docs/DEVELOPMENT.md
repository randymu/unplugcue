# Development and builds

**English** | [简体中文](DEVELOPMENT.zh-CN.md)

App users should download the ZIP from Releases; Xcode is not required to run it.

Development requires macOS, a Swift 6 toolchain, and Command Line Tools. Scripts currently use `/Library/Developer/CommandLineTools`; mock tests load XCTest from `/Applications/Xcode.app/Contents/Developer`. Set XCODE_ROOT for a different Xcode path. Complete Apple's installation and license requirements for your tools first.

From the repository root:

```sh
zsh scripts/test.command
zsh scripts/package-share.command
```

Packaging creates `Distribution/UnplugCue-<version>-macOS-universal.zip`. Existing output for the same version causes the script to stop. Preserve past releases and build in a fresh working copy. Signing is ad-hoc; Apple notarization is not performed.

The static app icon is drawn from geometric paths in `scripts/generate-app-icon.swift` (runtime selectable light/dark icon variants are rendered dynamically in `AppIconRenderer.swift` using the same geometry). Regenerate the bundled `.icns` with:

```sh
DEVELOPER_DIR=/Library/Developer/CommandLineTools zsh scripts/generate-app-icon.command
```

In 2.2.0, targets, executable and process use UnplugCue; the bundle identifier is com.randymu.UnplugCue. PreferencesStore.swift contains the isolated read-only legacy adapter. Do not run old and new versions simultaneously.

## Release provenance

Fix the source commit, build and test from it, and tag that same commit with the release version. Attach the app ZIP, SHA256SUMS, and build records to one Release. Checksums establish file consistency, not developer identity.

The 2.2.0 interface follows system languages using L10n.swift and en.lproj / zh-Hans.lproj in Sources/UnplugCue/Localization. Add every user-facing message to both Localizable.strings tables; packaging scripts copy them into the app. Keep English and Chinese documentation synchronized; English LICENSE remains authoritative.

No automatic updates, CI, or automatic publishing are configured. Releases are distributed manually. See LICENSE for restrictions on sale and paid integration.

DMG packaging: create a Python virtual environment, install scripts/dmg-requirements.txt, then run scripts/package-dmg.command with UNPLUGCUE_DMG_PYTHON set to that interpreter. dmgbuild is a build-time tool, not an app dependency. The script generates the background and Finder layout, adds /Applications as a symlink, and makes a compressed read-only DMG. It does not publish or notarize the app. Help/license files are copied by copy-bundled-docs.command before signing.
