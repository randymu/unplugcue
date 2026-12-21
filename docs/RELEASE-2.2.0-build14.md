# UnplugCue 2.2.0 — build 14 / 构建 14

Local preview, 2026-11-07. Not published on GitHub.
本地预览版，2026-11-07，尚未发布到 GitHub。

## English

Center the empty-drive icon, title and explanation together horizontally and vertically in the content area between the header and footer. Remove the fixed top padding and keep the empty state outside the scrolling drive list. Both English and Simplified Chinese use the same responsive layout, including the loading state. Multiline text remains centered.

Six offscreen previews of the actual MainView were checked: English/Chinese at normal, wide and portrait sizes. Pixel checks confirm horizontal centering and that vertical positions follow changes in window height. This was an offscreen layout check, not live interactive resizing. 47 automated tests, universal builds, image verification and copied-app signature verification passed. The preview helper did not start a desktop test app or access real drives. Installed application files were not replaced.

Dock behavior, the bilingual DMG without an orange arrow, embedded documentation and menu entries are preserved. The app is ad-hoc signed, not notarized. Real-drive operations and Intel hardware remain unverified.

## 简体中文

将未发现硬盘时的图标、标题和说明作为一个整体，在顶部标题与底部操作栏之间的内容区域中水平、垂直居中。移除固定的顶部间距，空状态独立于硬盘滚动列表。中英文以及读取中状态共用响应式布局，多行文字也保持居中。

已查看实际 MainView 在中英两种语言、普通/宽屏/竖长三种尺寸下的六份离屏预览，像素核对确认水平居中，垂直位置随窗口高度变化。本次并非实机鼠标拖拽缩放测试。47 项自动化测试、双架构构建、DMG 校验和复制后签名核验通过。未启动桌面测试副本，未读取或卸载真实硬盘，未替换已安装应用。

保留 Dock 行为、无橙色箭头的双语 DMG、内嵌文档和菜单入口。仅临时签名，未公证；真实硬盘操作及 Intel 真机仍待验证。
