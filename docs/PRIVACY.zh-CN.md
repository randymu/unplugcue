# 隐私和移除

[English](PRIVACY.md) | **简体中文**

不自动联网、收集遥测、上传数据、登录账号或自动更新。不安装后台服务或登录项。

为识别设备及检查占用，读取设备信息、挂载状态和进程打开文件的路径。逐盘提醒开关、自定义断电提醒秒数（`5–600 秒`）、界面外观与程序坞图标偏好均仅保存在本机 `~/Library/Application Support/UnplugCue/preferences.json`。旧版本可能保留 target.json、target-8t.json。这些本机文件不应随包分发。

不自动创建持久诊断日志。手动导出的诊断可能含设备名、UUID、挂载路径，分享前请审阅和脱敏。GitHub Issue 公开可见。

退出并删除应用后，可移除上述设置目录及用户 Library/Preferences/com.randymu.UnplugCue.plist。2.2.0 首次读取旧版 JSON 设置并写入新的 UnplugCue 格式，原文件保留供回退，不再更新。已进行隔离的迁移测试；替换真实旧安装的体验仍需人工验证。

旧版遗留文件：如确认不再回退，可另外在 `~/Library/Application Support/LaCieSafeOff/` 和 `~/Library/Preferences/com.randymu.LaCieSafeOff.plist` 移除旧设置。新版不会删除或改写这些原文件；macOS 管理的旧通知、启动记录与系统日志可能继续保留。
