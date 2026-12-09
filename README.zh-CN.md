<!-- doc-language: zh-CN -->
<!-- source-sha256: 93e28290a661c235630816b1f908b9b30abf6c8a3b29052a982d0554bde219c7 -->

<!-- l10n:r00 -->
# FineTune Scroll

<!-- l10n:language-nav -->
[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<!-- l10n:r01 -->
**调节 Mac 音量最快的方式——在菜单栏或 Dock 上滚动鼠标滚轮。**

<!-- l10n:r02 -->
一款简单的实用工具，无需打开音量滑块，只需滚动鼠标滚轮即可调节音量。基于 FineTune，加入菜单栏和 Dock 手势、键盘精细调节，以及英文之外的五种应用界面翻译。

<!-- l10n:r03 -->
基于 Ronit Singh 与贡献者们出色的 **[FineTune v1.9.0](https://github.com/ronitsingh10/FineTune/tree/v1.9.0)** 项目构建。

<!-- l10n:r04 -->
**版本 1.9.1**——[下载已签名的通用 DMG](https://github.com/shrill3713/FineTune/releases/tag/v1.9.1-scroll)。

<!-- l10n:release-build -->
**下载版本：**本次发布沿用已签名的预览版 14 下载文件，内容未变。应用和安装程序仍保留预览版 14 的构建标识，未重新构建。

<!-- l10n:review-notice -->
**翻译由机器辅助完成，尚待人工审核。欢迎熟练使用该语言的读者提出修正。**

<!-- l10n:r05 -->
## 功能

<!-- l10n:r06 -->
将光标停在可见的**菜单栏**或 **Dock** 上，包括其中的图标：

<!-- l10n:r07 -->
- **向上滚动：**将当前输出音量提高 5 个百分点。
- **向下滚动：**将当前输出音量降低 5 个百分点。
- **选择触发区域：**启用菜单栏滚轮控制、Dock 滚轮控制，或同时启用两者。
- **查看调整结果：**选择屏幕中央的经典音量指示器，或菜单栏附近的 Tahoe 交互式音量控件。

<!-- l10n:r08 -->
在**设置 → 快捷键**中启用手势，并在提示时授予辅助功能权限。两个滚轮控制选项默认均关闭。手势跟随当前 macOS 输出，使用 FineTune 的硬件、DDC 或软件音量处理方式。

<!-- l10n:r09 -->
请先显示自动隐藏的栏。需要使用离散式鼠标滚轮；不支持触控板、连续或平滑滚动、惯性滚动及横向滚动。已打开的菜单和 Dock 面板保留正常滚动行为。如果栏检测结果不确定，滚动会直接传递给原界面；首次滚动前请短暂停留。音量反馈遵循 macOS 的**调节音量时播放反馈**设置。

<!-- l10n:r10 -->
### 键盘精细调节

<!-- l10n:r11 -->
**滚轮快速调节，键盘精细微调。**

<!-- l10n:r12 -->
媒体键、已配置的音量快捷键和弹出面板的方向键控制，默认使用**微调（1.56%）步长**。精确步长为音量滑块的 1/64，即 1.5625 个百分点。菜单栏和 Dock 滚动仍为每格 5 个百分点。

<!-- l10n:r13 -->
在**设置 → 快捷键 → 音量步长**中选择**微调（1.56%）**、**精细（3.13%）**、**正常（6.25%）**或**大幅（12.5%）**。启用**媒体键控制**，即可通过 FineTune 使用音量键，并录制所需的自定义音量快捷键。媒体键调节当前输出；已配置的应用音量快捷键调节目标应用。在弹出面板中，使用 ↑/↓ 选择行、←/→ 调节音量；按住 Shift 会将方向键步长加倍。

<!-- l10n:r14 -->
微调默认值适用于全新安装、未保存步长的旧设置，以及设置重置。已有的已保存步长会保留。此设置不会改变栏上鼠标滚轮的调节幅度。

<!-- l10n:r15 -->
### Dock 访问

<!-- l10n:r16 -->
- **点击 Dock 图标：**在右上方菜单栏附近打开各应用和设备的独立音量控制。
- **右键点击 Dock 图标 → 设置…：**即使菜单栏拥挤，也能直接打开偏好设置。
- **从音量面板打开设置：**点击齿轮，或按 **⌘,**。

<!-- l10n:r17 -->
### 语言

<!-- l10n:r18 -->
**设置 → 通用 → 语言**提供系统默认、英语、简体中文、繁體中文、日本語、한국어 和 Русский。更改在重新启动后生效；可选择**立即重新启动**或**稍后**。重新启动会短暂中断音频处理，待生效提示会保留到下次启动。

<!-- l10n:r19 -->
系统默认遵循 macOS 的首选语言，并以英语作为回退语言。选择器与 macOS 共用应用专属语言偏好。重置音频设置会保留语言选择。

<!-- l10n:r20 -->
## 要求

<!-- l10n:r21 -->
- macOS **15.4 或更高版本**。
- 能产生离散滚轮事件的鼠标。部分平滑滚动鼠标不在支持范围内。
- 栏手势和媒体键拦截需要辅助功能权限。
- FineTune 的按应用音频处理需要音频录制权限。

<!-- l10n:platform-verification -->
**平台验证：**新增功能仅在 Apple Silicon（M 系列）Mac 上经过测试，尚未验证 Intel Mac 上的功能。下载包包含两种架构的二进制文件。

<!-- l10n:r22 -->
运行此分支前，请退出官方 FineTune。两款应用可以同时安装，但不能同时处理音频。本分支使用独立的程序包标识符、偏好、设置目录和 URL 方案（`finetune-scroll://`）。

<!-- l10n:r23 -->
## 安装已审核的预览版

<!-- l10n:r24 -->
1. 打开 DMG，将 **FineTune Scroll.app** 拖入**应用程序**。
2. 推出磁盘映像，然后启动已安装的应用。
3. 构建版本**已使用 Developer ID 签名，但未经 Apple 公证**。如果 macOS 阻止打开，请关闭提示，打开**系统设置 → 隐私与安全性**，为 FineTune Scroll 选择**仍要打开**，然后确认**打开**。如果 macOS 也阻止 DMG，请对磁盘映像重复此操作。
4. 点击 Dock 图标，在指针所在显示器右上方、菜单栏附近打开音量弹出面板。齿轮按钮或 **⌘,** 可打开设置；也可以右键点击 Dock 图标，直接选择**设置…**。关闭面板不会退出应用。
5. 在**设置 → 快捷键**中启用需要的手势，并在提示时授予辅助功能权限；如有需要，授权后退出并重新打开应用。
6. 如果 HDMI 输出的滑块无法调节音量，请在设备详情中启用 FineTune 的软件音量控制。

<!-- l10n:r25 -->
自动更新已关闭。源代码和各版本下载托管在[本分支仓库](https://github.com/shrill3713/FineTune)和 [GitHub 版本页面](https://github.com/shrill3713/FineTune/releases)。应用的下载标签页会打开该页面，绝不会安装上游 FineTune 更新。

<!-- l10n:r26 -->
## 联网与更新

<!-- l10n:r27 -->
基本音量控制、菜单栏和 Dock 手势、音量指示器、键盘快捷键、翻译、路由及本地 EQ 处理均可**离线**使用。

<!-- l10n:r28 -->
AutoEQ 需要联网下载耳机目录和未缓存的配置文件。没有缓存时可在启动时获取目录，也可刷新超过七天的缓存。已下载和导入的配置文件保存在本地，可供离线使用。

<!-- l10n:r29 -->
**设置 → 更新 → 打开 GitHub 版本页面**会打开本分支的手动下载页面。它不会比较版本、自动检查更新或安装更新。下载版本，以及打开外部项目或支持链接，需要互联网连接。

<!-- l10n:r30 -->
## 本地构建与验证

<!-- l10n:r31 -->
```sh
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO build
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGNING_ALLOWED=NO -skip-testing:FineTuneUITests test
python3 scripts/check_localizations.py
python3 scripts/check_docs_translations.py
python3 scripts/install_doc_hooks.py
python3 scripts/build_preview.py
python3 scripts/install_preview.py --launch
```

<!-- l10n:r32 -->
打包需要钥匙串中的 Developer ID Application 身份。如果存在多个身份，请将 `SIGNING_IDENTITY` 设为目标证书的哈希值。默认构建包含 Apple Silicon 和 Intel；`--arch arm64` 仅构建 Apple Silicon。打包会把已签名的 DMG、校验和及源代码清单写入 `build/preview/`，**不会上传**任何内容。成功后会删除临时应用副本。本地测试时，`install_preview.py` 会在固定路径替换已安装的应用，把旧预览版和重复生成的应用副本以 ZIP 归档形式移入废纸篓，并在启动前验证签名。运行前请退出所有 FineTune 进程。每个预览版的应用显示名称、关于页面和设置标题都会标明构建编号。此流程不进行公证。

<!-- l10n:r33 -->
手动触发的 GitHub 工作流程使用仓库机密 `APPLE_CERTIFICATE_BASE64`、`APPLE_CERTIFICATE_PASSWORD` 和 `KEYCHAIN_PASSWORD` 准备已签名的构建产物，不会发布版本。功能获得确认后，只能发布与产物清单匹配的干净、已打标签的源代码修订版，以及对应的 DMG 和校验和。

<!-- l10n:translation-policy -->
README 和版本说明的更改必须同时更新英文和全部五种译文。发布前请运行 `python3 scripts/check_docs_translations.py`。通过 `python3 scripts/install_doc_hooks.py` 安装本地推送前检查；CI 也会运行相同检查。只能通过经过验证的文档脚本生成或发布版本说明。这些检查能够发现缺失或过期的内容，但仍需要人工语言审核。

<!-- l10n:r34 -->
请参阅[上游变更审计](docs/UPSTREAM-CHANGE-AUDIT.md)、[验证状态](docs/VALIDATION.md)、[术语表](GLOSSARY.md)和[身份及更新策略决策](docs/adr/0001-independent-fork.md)。

<!-- l10n:r35 -->
## 关于此分支

<!-- l10n:r36 -->
基于 [Ronit Singh 与贡献者们的 FineTune](https://github.com/ronitsingh10/FineTune)。FineTune 的音频控制、EQ、路由和指示器设计均为上游成果。本分支加入栏手势、本地化及独立的分发身份。采用 [GPL-3.0](LICENSE) 许可；请保留原始版权和许可声明。上游功能和依赖项请参阅[上游 README](README.upstream.md)及现有第三方声明。
