# 系統設計：分層與資料流

| 層 | 位置 | 負責 | 不可以 |
| --- | --- | --- | --- |
| 畫面 | `Views/` | 呈現、把操作交給 Store | 直接呼叫 `APIClient` |
| 狀態 | `Stores/` | `@Observable` 狀態、登入、載入 | import SwiftUI 的 View |
| 連線 | `Services/` | API、鑰匙圈、圖片編碼 | 保存畫面狀態 |
| 規則 | `Models/` | 資料型別、集字格與落款的計算 | 依賴 SwiftUI 或連線 |

- 依賴方向固定往下。Store 在 `chinese_artworkApp.swift` 建立，以 `@Environment` 傳遞，不使用全域單例。
- 後端新增或缺少欄位時不能當掉：可能沒有的欄位用 Optional。不使用強制解包 `!` 與 `try!`。
- 非同步用 `async/await` 與 `.task`，畫面離開時會自動取消；換帳號後才回來的結果要丟棄，參考 `ChatStore.refresh`。

## 本專案的做法

- 資料夾是 file-system synchronized group，新增檔案會自動編譯，不用改 `project.pbxproj`。
- 同一份程式要能在 iOS、iPadOS、macOS、visionOS 編譯；只有部分平台支援的 API 用 `#if os(...)` 包起來，參考 `Theme/Surfaces.swift`。
- 專案預設在 `MainActor` 執行（`SWIFT_DEFAULT_ACTOR_ISOLATION`），耗時的工作要自己移到背景。
- 狀態用 `@Observable` 的 Store，放在 `Stores/`，以 `@Environment` 取得；公開內容用 `ContentStore` 的 `Remote`，只載入一次且失敗可重試。
- 連線失敗用 `reason(for:)` 顯示原因，不要只寫「發生錯誤」。
- 登入的 Token 只存鑰匙圈（`SessionKeychain`），不能存 `UserDefaults`。
