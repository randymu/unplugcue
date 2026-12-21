# Privacy

**English** | [简体中文](PRIVACY.zh-CN.md)

The app does not automatically connect to the internet, collect telemetry, upload data, sign in to an account, or update itself. It installs no background service or login item.

To identify drives and inspect open files, it reads device information, mount state, and file paths opened by processes. Per-drive reminder flags, custom reminder delay seconds (`5–600s`), app appearance preference, and Dock icon preference are stored locally at `~/Library/Application Support/UnplugCue/preferences.json`. Earlier installations may retain `target.json` and `target-8t.json` under their old directory; only their volume UUID reminder choices are imported, not drive names or device numbers. These personal files must not be included in release packages.

Persistent diagnostic logs are not created automatically. Manually exported diagnostics may contain device names, UUIDs, and mount paths. Review and redact them before sharing. Public GitHub issues can be read by others.

In 2.2.0, older JSON settings are read once from the previous support directory and saved in the new UnplugCue schema. The old files are kept for rollback and are no longer updated. Migration is covered by isolated tests; replacement of an actual old installation still requires manual verification. See [complete removal](UNINSTALL.md).

Legacy leftovers: if rollback is no longer needed, separately remove `~/Library/Application Support/LaCieSafeOff/` and `~/Library/Preferences/com.randymu.LaCieSafeOff.plist`. The new app does not delete or update those originals. Old notifications, launch records and system logs managed by macOS may remain.
