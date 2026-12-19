<!-- doc-language: zh-TW -->
<!-- source-sha256: 804f2951d55c2ce7e1aa767adf6f8b39c50b239e43c9c9632a7115f72bee99bc -->

<!-- l10n:icon -->
<img src="../../assets/icon.png" alt="FineTune Scroll" width="96" height="96">

<!-- l10n:intro -->
**在選單列或 Dock 上捲動即可調整 Mac 音量。**

<!-- l10n:description -->
FineTune Scroll 支援用雙指在觸控式軌跡板上平滑調整音量，也支援用滑鼠滾輪分格調整。它基於 FineTune，並提供鍵盤精細調整及英文以外的五種介面翻譯。

<!-- l10n:start -->
## 開始使用

<!-- l10n:steps -->
1. [下載 DMG](https://github.com/shrill3713/FineTune/releases/tag/v1.9.2-scroll)，開啟後將 **FineTune Scroll.app** 拖入「應用程式」。
2. 退出 DMG 並開啟 **FineTune Scroll**。請先結束官方 FineTune。
3. 右鍵點選 Dock 圖示 → **設定… → 快速鍵**。
4. 開啟 **Dock 滾輪控制**、**選單列滾輪控制**，或同時開啟兩者。預設均關閉。
5. 依提示授予**輔助使用**權限；各應用程式音訊控制還需要錄音權限。必要時重新開啟應用程式。
6. 在可見的 Dock 或選單列上用雙指垂直滑動，即可平滑調整音量。滑鼠滾輪每格調整 5 個百分點。
7. 使用 Mac 的音量鍵進行更精細的調整。**媒體鍵控制**預設開啟，步進為**微調（1.56%）**。

<!-- l10n:upgrade -->
**每次升級後**，結束 FineTune Scroll，再打開**系統設定 → 隱私權與安全性 → 輔助使用**。按一下 **−** 移除舊項目，再按一下 **+**，從**應用程式**加入新版本。開啟開關後重新啟動 FineTune Scroll。只關閉再開啟舊項目的開關無法授權新版本。

<!-- l10n:dock -->
## Dock 存取

選單列擁擠、應用程式圖示被隱藏時，仍可使用 Dock 圖示。點選可開啟音量控制；右鍵 → **設定…** 可開啟偏好設定。

<!-- l10n:language -->
## 語言

在**設定 → 一般 → 語言**中選擇系統預設、English、简体中文、繁體中文、日本語、한국어 或 Русский。系統預設跟隨 macOS，無法匹配時使用 English。選擇**立即重新啟動**或**稍後**；新語言在重新啟動後生效，重新啟動會短暫中斷音訊處理。

<!-- l10n:downloads -->
## 下載與說明

[最新版本](https://github.com/shrill3713/FineTune/releases/latest) · [所有版本](https://github.com/shrill3713/FineTune/releases) · [使用與安裝說明](../usage/README.md) · [文件](../README.md)

需要 **macOS 15.4 或更新版本**以及觸控式軌跡板或滑鼠滾輪。請手動下載更新。舊版本的下載已移除。如果 macOS 阻擋開啟應用程式，請參閱 1.9.2 發行說明的安裝步驟。

<!-- l10n:review-notice -->
**翻譯由機器輔助完成，尚待人工審核。歡迎熟練使用該語言的讀者提出修正。**

<!-- l10n:about -->
## 關於此分支

基於 [Ronit Singh 與貢獻者們的 FineTune](https://github.com/ronitsingh10/FineTune)。FineTune 的音訊控制、EQ、路由和指示器設計均為上游成果。本分支加入欄手勢、在地化及獨立的分發身分。採用 [GPL-3.0](../../LICENSE) 授權；請保留原始版權和授權聲明。上游功能和相依套件請參閱[上游 README](../upstream/README.upstream.md)及現有第三方聲明。
