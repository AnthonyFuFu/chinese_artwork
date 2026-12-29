---
paths:
  - "chinese_artwork/Views/**"
  - "chinese_artwork/Theme/**"
  - "chinese_artwork/ContentView.swift"
---

# 元件化、版型與導覽

- 版型：分頁外框只用 `PageStack` 與 `.pageChrome()`，內容寬度用 `.pageWidth()`。畫面不自己建立 `NavigationStack`。
- 導覽：推入的頁面加進 `Route`，切換分頁用 `AppRouter`；不要散落的 `isPresented` 旗標。
- 兩個以上畫面使用的元件才放 `Views/Components/`；新增前先看現有的 `LoadStateView`、`RemoteImage`、`FilterTabs`、`SectionHead`。
- `body` 太長或有獨立意義的區塊拆成小的 `View` 型別；小型 View 用參數接收資料，不要各自讀取環境。
- 重複的外觀寫成 `ViewModifier` 或 `ButtonStyle`，例如 `SealButtonStyle`。
- 新的畫面附上 `#Preview`，並放入需要的環境。
