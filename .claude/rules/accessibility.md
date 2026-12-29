---
paths:
  - "chinese_artwork/Views/**"
  - "chinese_artwork/Theme/**"
---

# 無障礙設計

- 只有圖示的按鈕要有 `accessibilityLabel`；裝飾圖片用 `accessibilityHidden(true)`；一張卡片用 `accessibilityElement(children: .combine)` 合併朗讀。
- 頁面與區塊標題加 `.accessibilityAddTraits(.isHeader)`，選取中的項目加 `.isSelected`。
- 文字支援 Dynamic Type：用系統字級，自訂字型加 `relativeTo:`。最大字級時內容仍可閱讀，不會被切掉。
- 可點的範圍至少 44×44pt（`Layout.tapTarget`）；用 `Button`，不用 `onTapGesture` 代替。
- 文字對比至少 4.5:1，不能只用顏色表達意思。
- 動畫尊重 `accessibilityReduceMotion`。
- 只能用手勢完成的操作要有按鈕替代。

## 尚未達到

- 部分小標示使用固定的 11pt，不會隨字級放大，例如 `CharacterRow`、`MessagesView`。
