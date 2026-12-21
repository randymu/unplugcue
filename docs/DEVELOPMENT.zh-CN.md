# 开发与构建

[English](DEVELOPMENT.md) | **简体中文**

普通使用者应从 Releases 下载 ZIP，无需 Xcode。

开发需要 macOS、Swift 6 工具链与 Command Line Tools。当前脚本使用 `/Library/Developer/CommandLineTools`；模拟测试还从 `/Applications/Xcode.app/Contents/Developer` 加载 XCTest。不同安装位置可用 XCODE_ROOT 配置测试。请先按 Apple 要求完成相应工具的安装与许可。

在仓库根目录：

```sh
zsh scripts/test.command
zsh scripts/package-share.command
```

打包生成 `Distribution/UnplugCue-<版本>-macOS-universal.zip`。同版本输出已存在时会停止，请保留历史包并在新工作副本构建。输出为本地临时签名，不执行 Apple 公证。

静态应用图标由 `scripts/generate-app-icon.swift` 的几何路径绘制（运行时切换的 4 款浅/深色 Dock 图标在 `AppIconRenderer.swift` 中基于同一几何比例实时矢量渲染）；如需重新生成 `.icns` 资源：

```sh
DEVELOPER_DIR=/Library/Developer/CommandLineTools zsh scripts/generate-app-icon.command
```

2.2.0 的 target、可执行文件与进程名均为 UnplugCue，应用标识为 com.randymu.UnplugCue，设置位于 Library/Application Support/UnplugCue。PreferencesStore.swift 集中保留只读旧设置兼容入口。不要同时运行新旧应用。

## 发布对应关系

先固定源码提交，从该提交构建并测试，再将同一提交标记为对应版本 tag。安装包、SHA256SUMS 和构建信息放同一个 Release。校验和只证明文件一致性，不提供开发者身份认证。

目前没有自动更新、持续集成或自动发布；更新通过 Releases 手动分发。许可限制售卖及收费集成，详见根目录 LICENSE。

语言资源：Sources/UnplugCue/Localization 中的 en.lproj 和 zh-Hans.lproj。两份 Localizable.strings 须同步维护；L10n.swift 按系统首选语言匹配，打包脚本复制语言资源。

DMG 打包：创建 Python 虚拟环境并安装 scripts/dmg-requirements.txt，将 UNPLUGCUE_DMG_PYTHON 指向该解释器后运行 scripts/package-dmg.command。dmgbuild 仅为打包工具，不进入应用依赖。脚本生成安装背景与 Finder 布局、添加指向 /Applications 的符号链接，输出压缩只读 DMG；不执行公开发布或公证。copy-bundled-docs.command 在签名前复制文档。
