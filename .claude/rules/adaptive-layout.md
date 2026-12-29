---
paths:
  - "chinese_artwork/Views/**"
  - "chinese_artwork/Theme/**"
---

# 適應不同裝置（響應式設計）

- 同一份畫面要能在小尺寸 iPhone、iPad、分割畫面與 Mac 視窗使用；不判斷裝置型號，不讀取螢幕寬度。
- 欄數用 `GridItem(.adaptive(minimum:))`，橫排放不下時用 `ViewThatFits` 改成直排。
- 不固定文字的高度，也不蓋住 safe area；鍵盤出現時，輸入欄位要看得到。
- 深色與淺色的色調都要看。

## 本專案的做法

- 左右留白與最大寬度一律用 `.pageWidth()`，不另外寫數字；顏色從 `@Environment(\.palette)` 取得，不寫死。
- 改畫面要看小尺寸 iPhone 與 iPad，確認標題與內容對齊；也要看放大字級。介面不使用 emoji。
