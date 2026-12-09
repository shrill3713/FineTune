<!-- doc-language: zh-TW -->
<!-- source-sha256: 93e28290a661c235630816b1f908b9b30abf6c8a3b29052a982d0554bde219c7 -->

<!-- l10n:r00 -->
# FineTune Scroll

<!-- l10n:language-nav -->
[English](README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Русский](README.ru.md)

<!-- l10n:r01 -->
**調整 Mac 音量最快的方式——在選單列或 Dock 上滾動滑鼠滾輪。**

<!-- l10n:r02 -->
一款簡單的實用工具，無需開啟音量滑桿，只需滾動滑鼠滾輪即可調整音量。基於 FineTune，加入選單列和 Dock 手勢、鍵盤精細調整，以及英文之外的五種 App 介面翻譯。

<!-- l10n:r03 -->
基於 Ronit Singh 與貢獻者們出色的 **[FineTune v1.9.0](https://github.com/ronitsingh10/FineTune/tree/v1.9.0)** 專案建置。

<!-- l10n:r04 -->
**版本 1.9.1**——[下載已簽署的通用版 DMG](https://github.com/shrill3713/FineTune/releases/tag/v1.9.1-scroll)。

<!-- l10n:release-build -->
**下載版本：**本次發布沿用已簽署的預覽版 14 下載檔案，內容未變。App 和安裝程式仍保留預覽版 14 的建置標示，未重新建置。

<!-- l10n:review-notice -->
**翻譯由機器輔助完成，尚待人工審核。歡迎熟練使用該語言的讀者提出修正。**

<!-- l10n:r05 -->
## 功能

<!-- l10n:r06 -->
將游標停在可見的**選單列**或 **Dock** 上，包括其中的圖示：

<!-- l10n:r07 -->
- **向上滾動：**將目前輸出音量提高 5 個百分點。
- **向下滾動：**將目前輸出音量降低 5 個百分點。
- **選擇觸發區域：**啟用選單列滾輪控制、Dock 滾輪控制，或同時啟用兩者。
- **查看調整結果：**選擇螢幕中央的經典音量指示器，或選單列附近的 Tahoe 互動式音量控制項。

<!-- l10n:r08 -->
在**設定 → 快速鍵**中啟用手勢，並在提示時授予輔助使用權限。兩個滾輪控制選項預設均關閉。手勢跟隨目前 macOS 輸出，使用 FineTune 的硬體、DDC 或軟體音量處理方式。

<!-- l10n:r09 -->
請先顯示自動隱藏的欄。需要使用離散式滑鼠滾輪；不支援觸控式軌跡板、連續或平滑滾動、慣性滾動及橫向滾動。已開啟的選單和 Dock 面板保留正常滾動行為。如果欄位偵測結果不確定，滾動會直接傳遞給原介面；首次滾動前請短暫停留。音量回饋遵循 macOS 的**調整音量時播放回饋**設定。

<!-- l10n:r10 -->
### 鍵盤精細調整

<!-- l10n:r11 -->
**滾輪快速調整，鍵盤精細微調。**

<!-- l10n:r12 -->
媒體鍵、已設定的音量快速鍵和彈出面板的方向鍵控制，預設使用**微調（1.56%）音量調整幅度**。精確音量調整幅度為音量滑桿的 1/64，即 1.5625 個百分點。選單列和 Dock 滾動仍為每格 5 個百分點。

<!-- l10n:r13 -->
在**設定 → 快速鍵 → 音量調整幅度**中選擇**微調（1.56%）**、**精細（3.13%）**、**正常（6.25%）**或**大幅（12.5%）**。啟用**媒體鍵控制**，即可通過 FineTune 使用音量鍵，並錄製所需的自訂音量快速鍵。媒體鍵調整目前輸出；已設定的 App 音量快速鍵調整目標 App。在彈出面板中，使用 ↑/↓ 選擇行、←/→ 調整音量；按住 Shift 會將方向鍵音量調整幅度加倍。

<!-- l10n:r14 -->
微調預設值適用於全新安裝、未儲存音量調整幅度的舊設定，以及設定重設。既有已儲存的音量調整幅度會保留。此設定不會改變欄上滑鼠滾輪的調整幅度。

<!-- l10n:r15 -->
### Dock 存取

<!-- l10n:r16 -->
- **按一下 Dock 圖示：**在右上方選單列附近開啟各 App 和設備的獨立音量控制。
- **以右鍵按一下 Dock 圖示 → 設定…：**即使選單列擁擠，也能直接開啟偏好設定。
- **從音量面板開啟設定：**按一下齒輪，或按 **⌘,**。

<!-- l10n:r17 -->
### 語言

<!-- l10n:r18 -->
**設定 → 一般 → 語言**提供系統預設、英語、简体中文、繁體中文、日本語、한국어 和 Русский。更改在重新啟動後生效；可選擇**立即重新啟動**或**稍後**。重新啟動會短暫中斷音訊處理，待生效提示會保留到下次啟動。

<!-- l10n:r19 -->
系統預設遵循 macOS 的偏好語言，並以英語作為備用語言。選擇器與 macOS 共用 App 專屬語言偏好。重設音訊設定會保留語言選擇。

<!-- l10n:r20 -->
## 要求

<!-- l10n:r21 -->
- macOS **15.4 或更高版本**。
- 能產生離散滾輪事件的滑鼠。部分平滑滾動滑鼠不在支援範圍內。
- 欄手勢和媒體鍵攔截需要輔助使用權限。
- FineTune 的按 App 音訊處理需要音訊錄製權限。

<!-- l10n:platform-verification -->
**平台驗證：**新增功能僅在 Apple Silicon（M 系列）Mac 上經過測試，尚未驗證 Intel Mac 上的功能。下載套件包含兩種架構的二進位檔案。

<!-- l10n:r22 -->
執行此分支前，請結束官方 FineTune。兩款 App 可以同時安裝，但不能同時處理音訊。本分支使用獨立的套件識別碼、偏好、設定目錄和 URL 方案（`finetune-scroll://`）。

<!-- l10n:r23 -->
## 安裝已審核的預覽版

<!-- l10n:r24 -->
1. 開啟 DMG，將 **FineTune Scroll.app** 拖入**應用程式**。
2. 推出磁碟映像，然後啟動已安裝的 App。
3. 建置版本**已使用 Developer ID 簽署，但未經 Apple 公證**。如果 macOS 阻止開啟，請關閉提示，開啟**系統設定 → 隱私與安全性**，為 FineTune Scroll 選擇**強制打開**，然後確認**開啟**。如果 macOS 也阻止 DMG，請對磁碟映像重複此操作。
4. 按一下 Dock 圖示，在指標所在顯示器右上方、選單列附近開啟音量彈出面板。齒輪按鈕或 **⌘,** 可開啟設定；也可以以右鍵按一下 Dock 圖示，直接選擇**設定…**。關閉面板不會結束 App。
5. 在**設定 → 快速鍵**中啟用需要的手勢，並在提示時授予輔助使用權限；如有需要，授權後結束並重新開啟 App。
6. 如果 HDMI 輸出的滑桿無法調整音量，請在設備詳情中啟用 FineTune 的軟體音量控制。

<!-- l10n:r25 -->
自動更新已關閉。原始碼和各版本下載託管在[本分支倉庫](https://github.com/shrill3713/FineTune)和 [GitHub 版本頁面](https://github.com/shrill3713/FineTune/releases)。App 的下載分頁會開啟該頁面，絕不會安裝上游 FineTune 更新。

<!-- l10n:r26 -->
## 連線與更新

<!-- l10n:r27 -->
基本音量控制、選單列和 Dock 手勢、音量指示器、鍵盤快速鍵、翻譯、路由及本機 EQ 處理均可**離線**使用。

<!-- l10n:r28 -->
AutoEQ 需要連線下載耳機目錄和未快取的描述檔。沒有快取時可在啟動時取得目錄，也可更新超過七天的快取。已下載和匯入的描述檔儲存在本機，可供離線使用。

<!-- l10n:r29 -->
**設定 → 更新 → 開啟 GitHub 版本頁面**會開啟本分支的手動下載頁面。它不會比較版本、自動檢查更新或安裝更新。下載版本，以及開啟外部專案或支援連結，需要網際網路連接。

<!-- l10n:r30 -->
## 本機建置與驗證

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
打包需要鑰匙圈中的 Developer ID Application 身分。如果存在多個身分，請將 `SIGNING_IDENTITY` 設為目標憑證的雜湊值。預設建置包含 Apple Silicon 和 Intel；`--arch arm64` 僅建置 Apple Silicon。打包會把已簽署的 DMG、檢查碼及原始碼清單寫入 `build/preview/`，**不會上傳**任何內容。成功後會刪除暫存 App 副本。本機測試時，`install_preview.py` 會在固定路徑替換已安裝的 App，把舊預覽版和重複生成的 App 副本以 ZIP 封存形式移入垃圾桶，並在啟動前驗證簽署。執行前請結束所有 FineTune 程序。每個預覽版的 App 顯示名稱、關於頁面和設定標題都會標明建置編號。此流程不進行公證。

<!-- l10n:r33 -->
手動觸發的 GitHub 工作流程使用倉庫機密 `APPLE_CERTIFICATE_BASE64`、`APPLE_CERTIFICATE_PASSWORD` 和 `KEYCHAIN_PASSWORD` 準備已簽署的建置產物，不會發布版本。功能獲得確認後，只能發布與產物清單相符的乾淨、已打標籤的原始碼修訂版，以及對應的 DMG 和檢查碼。

<!-- l10n:translation-policy -->
README 和版本說明的更改必須同時更新英文和全部五種譯文。發布前請執行 `python3 scripts/check_docs_translations.py`。通過 `python3 scripts/install_doc_hooks.py` 安裝本機推送前檢查；CI 也會執行相同檢查。只能通過經過驗證的文件指令碼生成或發布版本說明。這些檢查能夠發現缺失或過期的內容，但仍需要人工語言審核。

<!-- l10n:r34 -->
請參閱[上游變更審計](docs/UPSTREAM-CHANGE-AUDIT.md)、[驗證狀態](docs/VALIDATION.md)、[術語表](GLOSSARY.md)和[身分及更新策略決策](docs/adr/0001-independent-fork.md)。

<!-- l10n:r35 -->
## 關於此分支

<!-- l10n:r36 -->
基於 [Ronit Singh 與貢獻者們的 FineTune](https://github.com/ronitsingh10/FineTune)。FineTune 的音訊控制、EQ、路由和指示器設計均為上游成果。本分支加入欄手勢、在地化及獨立的分發身分。採用 [GPL-3.0](LICENSE) 授權；請保留原始版權和授權聲明。上游功能和相依套件請參閱[上游 README](README.upstream.md)及現有第三方聲明。
