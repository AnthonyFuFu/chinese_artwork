---
paths:
  - "chinese_artwork/**/*.swift"
---

# 懶載入與效能

- 長清單用 `List`、`LazyVStack`、`LazyVGrid`；`ForEach` 用穩定的 id，不用索引。
- 資料在畫面出現時才載入，切換分頁不重複下載。
- `body` 不做排序、解碼、格式化大量資料；先在 Store 或 Model 算好。
- 大圖先縮小再顯示與上傳，處理時離開 `MainActor`。
- 輪詢只在需要時進行，離開或登出就停止。
