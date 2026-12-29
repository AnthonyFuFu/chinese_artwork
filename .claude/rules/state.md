---
paths:
  - "chinese_artwork/**/*.swift"
---

# 狀態管理

| 狀態 | 放在哪裡 |
| --- | --- |
| 單一畫面的開關與輸入 | `@State private` |
| 父畫面的值 | 只讀用參數，要修改用 `@Binding` |
| 公開的後端資料 | `ContentStore` 的 `Remote` |
| 登入、對話、字典內容、色調 | `Stores/` |
| 跨分頁的篩選與選取 | `AppRouter` |
| 偏好設定 | `UserDefaults`，不能放 Token 或個資 |

- 使用 `@Observable`，不混用 `ObservableObject`、`@Published`。
- Store 的屬性用 `private(set)`，修改經由方法。能算出來的值用計算屬性。
- 登出時清掉前一個人的資料。
