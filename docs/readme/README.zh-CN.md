<!-- doc-language: zh-CN -->
<!-- source-sha256: 804f2951d55c2ce7e1aa767adf6f8b39c50b239e43c9c9632a7115f72bee99bc -->

<!-- l10n:icon -->
<img src="../../assets/icon.png" alt="FineTune Scroll" width="96" height="96">

<!-- l10n:intro -->
**在菜单栏或 Dock 上滚动即可调节 Mac 音量。**

<!-- l10n:description -->
FineTune Scroll 支持用双指在触控板上平滑调节音量，也支持用鼠标滚轮分格调节。它基于 FineTune，并提供键盘精细调节及英文以外的五种应用界面翻译。

<!-- l10n:start -->
## 开始使用

<!-- l10n:steps -->
1. [下载 DMG](https://github.com/shrill3713/FineTune/releases/tag/v1.9.2-scroll)，打开后将 **FineTune Scroll.app** 拖入“应用程序”。
2. 推出 DMG 并打开 **FineTune Scroll**。请先退出官方 FineTune。
3. 右键点击 Dock 图标 → **设置… → 快捷键**。
4. 开启 **Dock 滚轮控制**、**菜单栏滚轮控制**，或同时开启两者。默认均关闭。
5. 按提示授予**辅助功能**权限；各应用音频控制还需要录音权限。必要时重新打开应用。
6. 在可见的 Dock 或菜单栏上用双指纵向滑动，即可平滑调节音量。鼠标滚轮每格调节 5 个百分点。
7. 使用 Mac 的音量键进行更精细的调整。**媒体键控制**默认开启，步进为**微调（1.56%）**。

<!-- l10n:upgrade -->
**每次升级后**，退出 FineTune Scroll，然后打开**系统设置 → 隐私与安全性 → 辅助功能**。点击 **−** 移除旧条目，再点击 **+**，从**应用程序**添加新版本。打开开关后重新启动 FineTune Scroll。仅关闭并重新打开旧条目的开关无法为新版本授权。

<!-- l10n:dock -->
## Dock 访问

菜单栏拥挤、应用图标被隐藏时，仍可使用 Dock 图标。点击可打开音量控制；右键 → **设置…** 可打开偏好设置。

<!-- l10n:language -->
## 语言

在**设置 → 通用 → 语言**中选择系统默认、English、简体中文、繁體中文、日本語、한국어 或 Русский。系统默认跟随 macOS，无法匹配时使用 English。选择**立即重新启动**或**稍后**；新语言在重启后生效，重启会短暂中断音频处理。

<!-- l10n:downloads -->
## 下载与帮助

[最新版本](https://github.com/shrill3713/FineTune/releases/latest) · [所有版本](https://github.com/shrill3713/FineTune/releases) · [使用与安装帮助](../usage/README.md) · [文档](../README.md)

需要 **macOS 15.4 或更新版本**以及触控板或鼠标滚轮。请手动下载更新。旧版本的下载已移除。如果 macOS 阻止打开应用，请参阅 1.9.2 发行说明中的安装步骤。

<!-- l10n:review-notice -->
**翻译由机器辅助完成，尚待人工审核。欢迎熟练使用该语言的读者提出修正。**

<!-- l10n:about -->
## 关于此分支

基于 [Ronit Singh 与贡献者们的 FineTune](https://github.com/ronitsingh10/FineTune)。FineTune 的音频控制、EQ、路由和指示器设计均为上游成果。本分支加入栏手势、本地化及独立的分发身份。采用 [GPL-3.0](../../LICENSE) 许可；请保留原始版权和许可声明。上游功能和依赖项请参阅[上游 README](../upstream/README.upstream.md)及现有第三方声明。
