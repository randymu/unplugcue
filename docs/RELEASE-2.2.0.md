# UnplugCue 2.2.0 — System language and internal rename / 系统语言与内部更名

**Local preview, build 11. Not yet published on GitHub. / 本地预览版，构建 11，尚未发布至 GitHub。**

## English

The interface now follows macOS preferred languages. English uses English, Chinese uses Simplified Chinese; if no preferred language is supported, English is used. Restart after changing the system or per-app language. This covers the main window, menu bar, confirmation dialogs, app-generated errors, About, diagnostic export messages and notifications. Drive names, file paths, third-party application names and raw macOS command output are preserved.

The package, executable, process, source/test targets, bundle identifier (`com.randymu.UnplugCue`), notification identifiers, temporary directories and exported diagnostics now use UnplugCue.

New settings: `~/Library/Application Support/UnplugCue/preferences.json`. The first launch imports old per-drive reminder settings and earlier target-volume delay choices. Explicit per-drive choices take precedence. Once new settings exist, old files are not reread. Migration is atomic; corrupted, unreadable or newer-format settings produce an error instead of being overwritten. Old originals are kept for rollback and are no longer updated. Only migration and old-copy detection retain legacy identifiers in source; historical documents and macOS-managed records are not rewritten.

Because the bundle identifier changes, macOS may ask for notification permission again. Window placement and app-specific macOS language preferences belong to the new identity. Quit older copies before launching this version. The app detects an already running new or old copy and exits with an explanation.

47 automated tests pass, including language resolution, both translation tables, filename formatting, settings migration/failures and existing disk safety regressions. The packaged Chinese main window, About and duplicate-copy warning were checked on this Mac. The English main window and common dialogs were subsequently checked with an attached SSD on macOS 26.6.2; installed executable bytes match the preview. The status-bar popover, notification delivery, populated open-file results, real upgrade preference retention, real-drive unmounts/busy writes and Intel hardware remain unverified. No disk unmount was performed in this review. Ad-hoc signed, not notarized.

## 简体中文

界面按 macOS 首选语言顺序显示英文或简体中文，没有匹配语言时回退英文。修改系统语言或为本应用单独指定的语言后，退出再打开。覆盖主窗口、菜单栏、确认框、应用生成的错误、关于、诊断导出说明和通知。硬盘名称、文件路径、第三方应用名称及 macOS 原始输出不改写。

软件包、可执行文件、进程、源码/测试目标、应用标识 `com.randymu.UnplugCue`、通知标识、临时目录及诊断文件统一为 UnplugCue。

新设置位于 `~/Library/Application Support/UnplugCue/preferences.json`。首次启动迁移旧逐盘提醒设置及更早版本目标卷的等待设置，明确的逐盘选择优先；新版文件一旦存在，不再反复读取旧文件。迁移采用原子写入；文件损坏、不可读或格式较新时提示错误，不覆盖原内容。旧原文件保留以便回退，不再更新。代码仅在迁移与旧副本检测入口保留旧标识；历史文档、macOS 管理的旧通知/日志等不追溯改写。

因应用标识变化，可能需要重新允许通知；窗口位置及 macOS 单独指定的应用语言也属于新身份。打开新版前请退出旧副本，新版会检查并阻止同时运行。

47 项自动化测试通过，覆盖语言匹配、双语表、特殊文件名插值、设置迁移/失败及原有磁盘安全回归。本机已检查打包后中文主窗口、关于和重复启动提示。随后在 macOS 26.6.2 连接 SSD 检查了英文主窗口与常用对话框，已安装可执行文件与预览包一致。顶部状态栏弹出面板、通知送达、非空占用结果、真实旧偏好升级、真实硬盘卸载/写入忙碌和 Intel 真机仍待验证，本轮未执行磁盘卸载。仅临时签名，未完成 Apple 公证。

### Build 11 / 构建 11

Use the app’s actual U-shaped cable icon in the main-window header, replacing the old orange drive/status illustration. Drive-card and menu-bar symbols continue to indicate operating state.

主窗口标题区改用应用实际的 U 形线缆图标，替换旧的橙底硬盘/状态插画。硬盘卡片和菜单栏符号继续表示操作状态。
