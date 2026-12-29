---
paths:
  - "chinese_artwork/Models/**"
  - "chinese_artwork/Stores/**"
---

# 測試

- 規則與計算寫在 `Models/`，維持不依賴 SwiftUI，才能測試；結果要和網站、Android 相同。
- 加入測試 target 後，先測集字格、落款、春聯與資料解碼。

## 尚未達到

- 目前沒有測試 target，規則只能與網站、Android 的測試案例人工對照。
