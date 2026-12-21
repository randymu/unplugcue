# UnplugCue 2.2.0 — build 13 / 构建 13

Local preview, 2026-11-06. Not published on GitHub.
本地预览版，2026-11-06，尚未发布到 GitHub。

## English

- Show UnplugCue in the Dock while it is running. Keep the menu-bar status icon available.
- Reopen the main window through the normal system reopen action used by the Dock. Closing a window leaves the app available; Quit from the app menu, Command+Q or the Dock context menu exits it.
- Remove the orange arrow from the DMG background while retaining bilingual drag-to-Applications instructions, the application shortcut and documentation folder.
- Preserve the embedded offline guides and licenses and their menu entries.

47 automated tests, universal builds, image verification and strict code-signature verification after copying passed. Running-app metadata confirmed regular activation policy. Window reopening and app-menu Quit were checked; the UI tool could not directly control the native Dock panel. The actual DMG window was visually checked, then ejected. All test app processes were confirmed stopped. Installed app files were not replaced. Real-drive operations, Intel hardware and notification delivery remain unverified; signing is ad-hoc and the app is not notarized.

## 简体中文

- 运行时在 Dock 显示 UnplugCue 图标，同时保留顶部状态栏图标。
- 支持 Dock 使用的系统重新打开动作恢复主窗口。关闭窗口后应用仍可用；可从应用菜单、Command+Q 或 Dock 右键菜单完全退出。
- 去掉 DMG 背景上的橙色箭头，保留双语安装提示、Applications 快捷方式和说明文件夹。
- 保留内嵌离线帮助、许可及菜单入口。

47 项自动化测试、双架构构建、镜像校验及复制后严格签名核验通过。运行元数据确认常规应用模式，已检查窗口重新打开与应用菜单退出；工具无法直接操作系统 Dock 面板。已实际核对 DMG 窗口并推出镜像，所有测试应用进程已确认停止。未替换已安装应用。真实硬盘操作、Intel 真机及通知送达仍待验证；仅临时签名，未公证。
