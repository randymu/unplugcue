# UnplugCue 2.2.0 — build 12 / 构建 12

Local preview, 2026-11-06. Not published on GitHub.
本地预览版，2026-11-06，尚未发布到 GitHub。

## English

- Add a bilingual, read-only DMG with an app-to-Applications arrow, Applications shortcut and Guide & License folder.
- Include English and Chinese usage instructions, the full license and a Chinese explanation both in the DMG and inside the app.
- Add User guide to the Help menu and View license to the app menu; both are also included in the status-bar popover. Remove About from the main-window footer.
- Verify that documents still open from the copied app after ejecting the DMG.

47 automated tests, universal builds, image checksums and strict signature verification after copying pass. The main menu guide/license actions were checked in Chinese; new English menu resources were checked by automated tests. The status-bar popover itself was not manually exercised. Real-drive unmounts/busy writes, real upgrade preference retention, notification delivery and Intel hardware remain unverified. Ad-hoc signed, not notarized.

## 简体中文

- 增加双语只读 DMG，包含拖拽箭头、Applications 快捷方式，以及“使用说明与许可 · Guide & License”文件夹。
- 中英文使用说明、完整许可及中文解释既放在 DMG 中，也内嵌在应用里。
- 顶部“帮助”菜单增加“使用帮助”，UnplugCue 应用菜单增加“查看许可”；菜单栏弹出面板也提供两项入口。移除主窗口底部的关于按钮。
- 验证应用复制出来、推出 DMG 后仍可从菜单打开内部文档。

47 项自动化测试、双架构构建、镜像校验及复制后严格签名核验通过。已实际操作中文主菜单的帮助/许可入口，新英文菜单资源通过自动化核对；状态栏弹出面板本身未人工操作。真实卸载/忙碌写入、真实旧偏好升级、通知送达与 Intel 真机仍待验证。仅临时签名，未公证。
