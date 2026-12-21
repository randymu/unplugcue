# UnplugCue 2.2.0 — build 21 / 构建 21

Public release, 2026-12-21.  
公开正式版，2026-12-21。

## English

### Highlights (builds 17–21)
- **Clean, brand-free main window & bottom-left tray (build 20)**: Remove the sidebar logo and repeated `UnplugCue` header text from the main window and empty state; place **Help & More** and **Settings** in a compact bottom-left tray.
- **New Settings sheet (build 20)**:
  - **Custom power-off reminder delay**: Configure countdown duration from `5` to `600` seconds (default `60s`) via numeric input, steppers, or quick presets (`30s/60s/90s/120s`); drive cards and progress rings update dynamically.
  - **App appearance**: Choose **System**, **Light**, or **Dark** UI mode independently for windows, sheets, and the menu-bar popover.
  - **4 Dock icon styles**: Pick from 4 geometric icon styles (warm light + 3 dark variants) with an optional **Follow macOS appearance** switch for independent Light/Dark system slots.
- **Plain-language guide toggle (build 19)**: Split **Help & More → User Guide** actions into **Explain simply / Standard steps** and **Open offline guide** so newcomers can switch to plain explanations in place.
- **Full Dark Mode & edge-to-edge sidebar (builds 17–18)**: Complete macOS Light/Dark adaptive palette, edge-to-edge dark left sidebar, and consistent spacing/sizing across English and Simplified Chinese.
- **UTF-8 `lsof` decoding & CLI diagnostics fix (build 21)**: Decode `lsof` `\xHH` UTF-8 byte escapes and `\\`/`\n` sequences cleanly so non-ASCII Chinese folder/file names and mount points render accurately; handle `--diagnostics` before the GUI single-instance check.

### Verification & Provenance
- **Automated tests**: `51/51` passed (`scripts/test.command`), including `lsof` UTF-8/escape decoding, v1 `preferences.json` compatibility, `5–600s` delay clamping, and all 12 appearance/icon combinations.
- **Real-device checks**: Verified on `MacBookPro18,2` (`Apple M1 Max`, `macOS 26.6.2`) with a `2.0 TB LaCie Rugged USB-C Media` (`disk4`, `Journaled HFS+`) via headless read-only discovery/`--diagnostics` alongside a running GUI copy, plus real-use UI captures of mounted, busy, unmount-refused, zero-process, and Settings screens.
- **Installers & checksums**: Built from the tagged `v2.2.0` commit as universal `arm64` + `x86_64` binaries (ad-hoc signed, not notarized). Exact `SHA256SUMS`, `SOURCE-SHA256SUMS.txt`, and `BUILD-INFO.json` are attached to the GitHub Release.

---

## 简体中文

### 主要更新（构建 17–21）
- **主界面极致留白与左下角托盘双钮（构建 20）**：移除左侧边栏与右侧空态的 Logo 及 `UnplugCue` 字样；左下角改为 **“帮助与更多”** 与 **“设置”** 托盘入口。
- **全新「设置」弹窗（构建 20）**：
  - **断电提醒时长**：支持 `5–600 秒`（默认 `60 秒`）自定义输入、步进微调与快捷预设，硬盘卡开关文案与倒计时环同步联动。
  - **界面外观**：支持 **跟随系统 / 浅色 / 深色** 切换，实时作用于主窗口、弹窗与顶部状态栏浮窗。
  - **程序坞图标**：4 款几何图标样式任选，支持开关 **跟随系统深浅自动切换** 或固定单一图标。
- **「使用帮助」大白话原地切换（构建 19）**：底部拆为 **“换大白话看看 ⇄ 切回标准步骤”** 与 **“打开离线使用说明”**，支持原地切换三段新人通俗解释。
- **全面 Dark Mode 与贴顶边栏（构建 17–18）**：完成全套浅/深色自适应视觉，左侧深色边栏贴顶延伸，统一中英文布局节奏。
- **修复占用列表中文路径转义显示与诊断命令行入口（构建 21）**：解码 `lsof` 输出的 `\xHH` UTF-8 字节与常见反斜杠转义，正常显示中文目录/文件名；`--diagnostics` 命令行支持在界面已运行时导出只读诊断信息。

### 验证与文件追溯
- **自动化测试**：`51` 项全部通过（`0` 失败），涵盖 `lsof` 中文/Emoji 解码、旧版设置兼容、`5–600s` 限幅及全部 12 种外观/图标解耦组合。
- **真机非破坏性核验**：已在 `MacBookPro18,2`（`Apple M1 Max` / `macOS 26.6.2`）外接 `LaCie Rugged USB-C Media`（`2.0 TB`，`disk4`，`Journaled HFS+`）上验证并发 `--diagnostics` 只读识别，并留存构建 20+ 真机挂载、占用提示、系统拒绝卸载复查与设置弹窗截图。
- **通用安装包（`arm64` + `x86_64`，本地临时签名，未公证）**：直接从 `v2.2.0` 对应源码提交构建与打包，随 Release 附件提供 `SHA256SUMS`、`SOURCE-SHA256SUMS.txt` 与 `BUILD-INFO.json`。
