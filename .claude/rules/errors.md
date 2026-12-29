---
paths:
  - "chinese_artwork/**/*.swift"
---

# 錯誤處理

- 讀取資料的區塊用 `LoadStateView` 顯示載入中、失敗與重試；沒有資料時另外說明，可用 `ContentUnavailableView`。
- 一個區塊失敗不影響其他區塊。
- 錯誤用 `reason(for:)` 轉成使用者看得懂、知道怎麼處理的文字。
- 送出時停用按鈕，失敗時保留輸入內容。取消（`CancellationError`）不是錯誤，不要顯示。
- 只有真的可以忽略時才用 `try?`，並寫明原因。
- 登入過期時清除登入狀態，引導重新登入。
