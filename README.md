# 映匣 YingXia

[![构建与测试](https://github.com/vict1238/YingXia/actions/workflows/checks.yml/badge.svg?branch=main)](https://github.com/vict1238/YingXia/actions/workflows/checks.yml)

映匣是 Windows 和 Android 上的多来源影视播放器。可以用片名、拼音或首字母搜索，在同一页选择来源和集数。下次打开收藏或历史记录，就能从上次停下的位置继续播放。

## 下载

| 平台 | 安装包 | 系统要求 | 校验 |
| --- | --- | --- | --- |
| Windows | [2.3.0 · EXE · 58 MiB](https://github.com/vict1238/YingXia/releases/download/v2.3.0/YingXia_v2.3.0_Native_Windows_x64.exe) | Windows x64 | [SHA-256](https://github.com/vict1238/YingXia/releases/download/v2.3.0/YingXia_v2.3.0_Native_Windows_x64.exe.sha256.txt) |
| Android 手机、平板和电视 | [2.3.2 · APK · 126 MiB](https://github.com/vict1238/YingXia/releases/download/v2.3.2/YingXia_v2.3.2_Android.apk) | Android 8.0 及以上，支持 ARM64、ARMv7 和 x86_64 | [SHA-256](https://github.com/vict1238/YingXia/releases/download/v2.3.2/YingXia_v2.3.2_Android.apk.sha256.txt) |

[更新日志](CHANGELOG.md) · [全部版本](https://github.com/vict1238/YingXia/releases) · [校验方法](docs/PUBLICATION.md) · [反馈问题](https://github.com/vict1238/YingXia/issues/new/choose)

**Windows** 先退出旧版，再双击 EXE。首次启动会解压并校验运行文件。原生版和旧 WebView 版共用 `%LOCALAPPDATA%\YingXia\standalone` 下的收藏、历史和来源设置。

> 已发布的 2.3.0 EXE 在 Windows 文件属性中仍显示 2.2.0。可用上表的 SHA-256 核对下载文件。主分支已修正后续构建的版本信息。

**Android** 使用同一签名的旧版可以直接覆盖安装。收藏和播放历史存在应用私有目录，与电脑分开保存。

## 在电视上搜片

在「搜索影片」里选「遥控器输入」，用方向键移动、确定键选字。例如输入 `bofang`，按上键就能选中「播放」。也可以直接提交拼音或首字母。选字在本机完成，电视没有系统输入法时也能用。

<img src="docs/images/tv-keyboard.png" width="720" alt="Android TV 遥控器输入界面，拼音 bofang 的首个候选是播放">

## 播放和换源

- **搜索**支持近似片名，优先显示能访问的结果。只有动态网页、无法取得媒体地址的来源会提示换源。
- **遇到卡顿**可以启用提前缓存。找到同一作品、年份、季数和集数的可用来源后，确认换源即可从当前位置继续。
- **播放中**可以调节音量、倍速、画面比例和进度。在 Android 上长按画面可临时切到 2 倍速，松开恢复。清空历史会一并删除播放断点，保留收藏。
- **广告跳过**依据 HLS 清单里的明确标记，可在播放设置中关闭。画面内嵌广告和未标记片段仍会播放。
- **FSR1 超分**默认关闭。轻量和增强两档最高输出 1920×1080，持续渲染压力过大时会降档。可以单独设置下次启动的默认档位。

## 来源管理

在「来源与诊断」里可以启停来源、测速、添加自定义 CMS 接口和手动更新。测速显示目录接口的响应时间。判断影片能否流畅播放，还要看实际视频线路。

2.3 系列随包提供 30 个 CMS、16 个 Kazumi 规则和 1 个既有目录。应用按需读取 [88lin/video_vip](https://github.com/88lin/video_vip) 的配置和 [KazumiRules](https://github.com/Predidit/KazumiRules) 的规则，按 [Kazumi](https://github.com/Predidit/Kazumi) 协议检查兼容性。更新保留自定义来源、开关和测速记录，失败时沿用原配置。可以关闭自动更新。

## 源码与构建

界面使用 Flutter，播放使用 media_kit 和 libmpv。Go 后台负责来源配置、搜索和访问检查。

| 平台 | 界面与播放器 | Go 后台 | 对应发布源码 |
| --- | --- | --- | --- |
| Windows | [客户端和单文件启动器](native_windows_client/) | [Windows 后台](native_windows_core/) | [2.3.0 源码包](https://github.com/vict1238/YingXia/releases/download/v2.3.0/YingXia_v2.3.0_Native_Windows_Source.zip) |
| Android | [客户端和电视遥控输入](native_android_client/) | [JNI 后台](native_android_core/) | [2.3.2 标签](https://github.com/vict1238/YingXia/tree/v2.3.2) |

从 [构建与测试](docs/BUILD.md) 开始。各版安装包、说明及校验信息见 [发布记录](docs/PUBLICATION.md)。

<details>
<summary>历史版本和交接记录</summary>

- [Windows WebView 1.3.2](current_source/) 使用系统 WebView2。
- 原生 2.0 保留[客户端](native_client/)和[共享后台](native_core/)。
- [Python 原型](legacy_python/) 使用 Python 3.10+ 和 Edge 或 Chrome。
- [2026 年 10 月交接记录](docs/handoff/README.md) · [上游源码与许可](source_audit/)

</details>

## 开发人员

- **翻翻蓄小激光** · [cqh.vict1238@gmail.com](mailto:cqh.vict1238@gmail.com)
- **流风驻尘闲** · [yuchihaobo@gmail.com](mailto:yuchihaobo@gmail.com)

## 许可与第三方来源

当前原生版和 WebView 版的映匣应用源码按 **GPL-3.0-or-later** 发布，见现有 [GPL 许可文本](current_source/LICENSE.txt) 与各目录说明；Python 原型按其 [GPL-3.0 说明](legacy_python/THIRD_PARTY_NOTICES.md) 保留。第三方代码、规则和运行组件分别适用各自许可证。

原生版包含 Flutter / Dart、media_kit、libmpv、FFmpeg、AMD FSR1、Go 依赖及来源规则的许可与来源记录；Windows 随包 Microsoft 运行组件适用其可再发行条款。详细版本、上游源码、修改与构建配方见 [Windows 第三方说明](native_windows_client/THIRD_PARTY_NOTICES.md)、[Android 第三方说明](native_android_client/THIRD_PARTY_NOTICES.md) 和 [WebView 第三方说明](current_source/THIRD_PARTY_NOTICES.md)。

