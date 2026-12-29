# 墨山河 chinese_artwork（iOS App）

SwiftUI App，功能與設計對應網站 `chinese-artwork`（連字號）與 Android App `ChineseArtworkApp`，共用後端 `ChineseArtwork`。功能與資料夾說明見 `README.md`。

## 建置與檢查

- 需要 macOS 與 Xcode 26.4 以上：`xcodebuild -project chinese_artwork.xcodeproj -scheme chinese_artwork -destination 'generic/platform=iOS Simulator' build`
- 在 macOS 上可以用 `.mcp.json` 的 XcodeBuildMCP 編譯、執行模擬器與截圖。
- 目前沒有測試 target。改完要編譯並在模擬器看過；**在 Linux 或 Windows 上無法編譯，回報時要明講「沒有編譯過」**，不能說已完成驗證。

## 必須遵守

- **三個前端一起改**：功能或規則有變動，網站與 Android 也要同步，並回報三邊各自的狀態。
- `chinese_artwork/Resources/site_pages.json` 在三個專案各有一份，內容必須完全相同。
- **先問再做**：push 每次都要使用者同意。
- App 固定連到正式站（`Services/APIClient.swift`）。測試註冊、訊息與意見回報會寫進正式資料，要先告訴使用者。

## 程式慣例

- 資料夾是 file-system synchronized group，新增檔案會自動編譯，不用改 `project.pbxproj`。
- 同一份程式要能在 iOS、iPadOS、macOS、visionOS 編譯；只有部分平台支援的 API 用 `#if os(...)` 包起來，參考 `Theme/Surfaces.swift`。
- 專案預設在 `MainActor` 執行（`SWIFT_DEFAULT_ACTOR_ISOLATION`），耗時的工作要自己移到背景。
- 狀態用 `@Observable` 的 Store，放在 `Stores/`，以 `@Environment` 取得；公開內容用 `ContentStore` 的 `Remote`，只載入一次且失敗可重試。
- 連線失敗用 `reason(for:)` 顯示原因，不要只寫「發生錯誤」。
- 登入的 Token 只存鑰匙圈（`SessionKeychain`），不能存 `UserDefaults`。

## 畫面

- 左右留白與最大寬度一律用 `.pageWidth()`，不另外寫數字；顏色從 `@Environment(\.palette)` 取得，不寫死。
- 改畫面要看小尺寸 iPhone 與 iPad，確認標題與內容對齊；也要看放大字級。介面不使用 emoji。
