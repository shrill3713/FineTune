<!-- doc-language: zh-CN -->
<!-- source-sha256: 42aa48c6f3cbdd11d8e2ff3195ef7a946e24ae1e92fc2a1289b737cf17feac14 -->

<!-- l10n:title -->
# 使用与开发

<!-- l10n:language-nav -->
[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<!-- l10n:r05 -->
## 功能

<!-- l10n:r06 -->
将光标停在可见的**菜单栏**或 **Dock** 上，包括其中的图标：

<!-- l10n:r07 -->
- **向上滚动：**将当前输出音量提高。
- **向下滚动：**将当前输出音量降低。
- **选择触发区域：**启用菜单栏滚轮控制、Dock 滚轮控制，或同时启用两者。
- **查看调整结果：**选择屏幕中央的经典音量指示器，或菜单栏附近的 Tahoe 交互式音量控件。

<!-- l10n:r08 -->
在**设置 → 快捷键**中启用手势，并在提示时授予辅助功能权限。两个滚轮控制选项默认均关闭。手势跟随当前 macOS 输出，使用 FineTune 的硬件、DDC 或软件音量处理方式。

<!-- l10n:r09 -->
请先显示自动隐藏的栏。在触控板上用两根手指纵向滑动，音量会随滑动距离平滑变化，抬起手指后停止。离散式鼠标滚轮每格调节 5 个百分点。横向滚动和惯性滚动会继续传递。已打开的菜单和 Dock 面板保留正常滚动行为。如果栏检测结果不确定，滚动会直接传递给原界面；首次滚动前请短暂停留。音量反馈遵循 macOS 的**调节音量时播放反馈**设置。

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

<!-- l10n:r20 -->
## 要求

<!-- l10n:r21 -->
- macOS **15.4 或更高版本**。
- 触控板或能产生滚轮事件的鼠标。
- 栏手势和媒体键拦截需要辅助功能权限。
- FineTune 的按应用音频处理需要音频录制权限。

<!-- l10n:platform-verification -->
**平台验证：**新增功能仅在 Apple Silicon（M 系列）Mac 上经过测试，尚未验证 Intel Mac 上的功能。下载包包含两种架构的二进制文件。

<!-- l10n:r22 -->
运行此分支前，请退出官方 FineTune。两款应用可以同时安装，但不能同时处理音频。本分支使用独立的程序包标识符、偏好、设置目录和 URL 方案（`finetune-scroll://`）。

<!-- l10n:r23 -->
## 安装帮助

<!-- l10n:r24 -->
1. 打开 DMG，将 **FineTune Scroll.app** 拖入**应用程序**。
2. 推出磁盘映像，然后启动已安装的应用。
3. 构建版本**已使用 Developer ID 签名，但未经 Apple 公证**。如果 macOS 阻止打开，请关闭提示，打开**系统设置 → 隐私与安全性**，为 FineTune Scroll 选择**仍要打开**，然后确认**打开**。如果 macOS 也阻止 DMG，请对磁盘映像重复此操作。
4. 点击 Dock 图标，在指针所在显示器右上方、菜单栏附近打开音量弹出面板。齿轮按钮或 **⌘,** 可打开设置；也可以右键点击 Dock 图标，直接选择**设置…**。关闭面板不会退出应用。
5. 在**设置 → 快捷键**中启用需要的手势，并在提示时授予辅助功能权限；如有需要，授权后退出并重新打开应用。
6. 如果 HDMI 输出的滑块无法调节音量，请在设备详情中启用 FineTune 的软件音量控制。

**每次升级后**，请在辅助功能中移除 FineTune Scroll，再重新添加。把现有开关关闭后再打开，无法为新版本授权。

1. 退出 **FineTune Scroll**，打开**系统设置 → 隐私与安全性 → 辅助功能**。
2. 选中 **FineTune Scroll**，点击 **−**。点击 **+**，从**应用程序**中选择 **FineTune Scroll.app**，然后打开它的开关。
3. 重新打开 FineTune Scroll，确认已在**设置 → 快捷键**中启用手势，然后在可见的 Dock 和菜单栏上用触控板或鼠标滚轮测试。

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
xcodebuild -project FineTune.xcodeproj -scheme FineTune -configuration Debug CODE_SIGN_IDENTITY=- ENABLE_HARDENED_RUNTIME=NO -skip-testing:FineTuneUITests test
python3 scripts/check_localizations.py
python3 scripts/render_readme.py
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
请参阅[上游变更审计](../UPSTREAM-CHANGE-AUDIT.md)、[验证状态](../VALIDATION.md)、[术语表](../GLOSSARY.md)和[身份及更新策略决策](../adr/0001-independent-fork.md)。

<!-- l10n:review-notice -->
**翻译由机器辅助完成，尚待人工审核。欢迎熟练使用该语言的读者提出修正。**
