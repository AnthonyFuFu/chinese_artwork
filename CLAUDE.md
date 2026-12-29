# 墨山河 chinese_artwork（iOS App）

SwiftUI App，功能與設計對應網站 `chinese-artwork`（連字號）與 Android App `ChineseArtworkApp`，共用後端 `ChineseArtwork`。功能與資料夾說明見 `README.md`。

## 開發憲法

- View 只描述畫面，Store 保存狀態，Service 連線，Model 放規則與資料。一個檔案只做其中一件事。
- 遵守 Apple 的操作習慣，優先使用系統元件；功能與規則和網站一致，外觀不必一模一樣。
- 每個會讀取資料的畫面都要處理四種狀態：載入中、沒有資料、失敗、成功。四種都要實際看過。
- 規範互相衝突時的順序：安全與資料正確、使用者能不能用（含無障礙）、效能、寫法一致。
- 先用最簡單的做法。同樣的東西出現第二次才抽共用，真的有多種做法才用設計模式。
- 新寫的程式必須符合規範。各份規範最後的「尚未達到」是舊程式的落差：改到那裡時提出來，由使用者決定要不要一起改；補好後刪掉那一行。

各主題的規範，改到相關檔案時會自動載入；設計新功能前，先讀相關的幾份：

- `.claude/rules/architecture.md`：系統設計：分層與資料流
- `.claude/rules/components.md`：元件化、版型與導覽
- `.claude/rules/state.md`：狀態管理
- `.claude/rules/performance.md`：懶載入與效能
- `.claude/rules/errors.md`：錯誤處理
- `.claude/rules/adaptive-layout.md`：適應不同裝置（響應式設計）
- `.claude/rules/accessibility.md`：無障礙設計
- `.claude/rules/store-listing.md`：App 資訊（對應網站的 SEO 與 Meta）
- `.claude/rules/testing.md`：測試

## 建置與檢查

- 需要 macOS 與 Xcode 26.4 以上：`xcodebuild -project chinese_artwork.xcodeproj -scheme chinese_artwork -destination 'generic/platform=iOS Simulator' build`
- 在 macOS 上可以用 `.mcp.json` 的 XcodeBuildMCP 編譯、執行模擬器與截圖。
- 目前沒有測試 target。改完要編譯並在模擬器看過；**在 Linux 或 Windows 上無法編譯，回報時要明講「沒有編譯過」**，不能說已完成驗證。

## 必須遵守

- **三個前端一起改**：功能或規則有變動，網站與 Android 也要同步，並回報三邊各自的狀態。
- `chinese_artwork/Resources/site_pages.json` 在三個專案各有一份，內容必須完全相同。
- **先問再做**：push 每次都要使用者同意。
- App 固定連到正式站（`Services/APIClient.swift`）。測試註冊、訊息與意見回報會寫進正式資料，要先告訴使用者。
