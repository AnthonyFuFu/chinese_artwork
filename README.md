# 墨山河 chinese_artwork

「墨山河」的 iOS App，以 SwiftUI 開發。內容與設計對應網站前端
[chinese-artwork](https://github.com/AnthonyFuFu/chinese-artwork)（Angular）。

## 功能

| 分頁 | 內容 |
| --- | --- |
| 首頁 | 輪播、最新消息、精選專題；文章可點進詳細頁 |
| 藝術家 | 藝術家名錄，可依古代／近現代／當代篩選 |
| 藝術品 | 藝術品收藏，可依作品分類篩選 |
| 字典 › 字典 | 輸入一句話，為每個字挑字形，排進直書的集字格（十字格、九宮格、無框）或春聯（三聯、二聯、四字） |
| 字典 › 部首 | 康熙 214 部首與字典收錄的字；收集要寫的字後帶到字典 |
| 字典 › 詩詞 | 依朝代 → 作者選一首名詩，把整首的字帶到字典 |
| 字典 › 春聯 | 用關鍵字或類別查春聯、橫批與四字吉語，可另選橫批；點一副就換成合適的春聯紙 |
| 搜尋 | 以姓名、作品、朝代、典藏地找藝術家與藝術品 |

右上角頭像可進入個人資料與帳號設定（七種色調、集字格預設值），右下角是客服對話；頁尾可開啟關於、聯繫、隱私與條款。

## 環境需求

- Xcode 26.4 以上
- 部署目標：iOS／iPadOS／macOS／visionOS 26.4

## 開始開發

```bash
git clone https://github.com/AnthonyFuFu/chinese_artwork.git
cd chinese_artwork
open chinese_artwork.xcodeproj
```

在 Xcode 選一個 iPhone 模擬器後按 ▶︎ 即可執行。
專案使用 Xcode 的 file-system synchronized group，資料夾內新增的檔案會自動納入編譯。

左右留白與最大寬度一律用 `.pageWidth()`，不要另外寫數字。

## AI 協作（MCP）

`.mcp.json` 設定了 [XcodeBuildMCP](https://github.com/getsentry/XcodeBuildMCP)，讓 Claude Code 能編譯、在模擬器執行與截圖。
需要 macOS、Xcode 與 Node.js 18 以上。

## 專案結構

```
chinese_artwork/
├── Theme/       # 設計 token、七種色調、書法字體、背景與玻璃面板（對應網站的 tokens.css）
├── Models/      # 資料模型
├── Services/    # 後端 API、頭像壓縮
├── Stores/      # 跨畫面共用的狀態：後端內容、查字、色調、帳號、客服、分頁
├── Views/       # 各分頁畫面，共用元件在 Components/
└── Resources/   # Fonts/（Noto Serif TC）
```

## 資料來源

- **文章、輪播、藝術家、藝術品、字形圖片、部首、詩詞、春聯**：來自後端 API，網址在 `Services/APIClient.swift`。
- **關於、聯繫、隱私與條款**：`chinese_artwork/Resources/site_pages.json`，三個專案各放一份相同的檔案，修改時要一起更新。
- **客服回覆**：與網站相同，為模擬回覆。
- **個人資料、色調、集字格預設值**：存在這台裝置（UserDefaults）。

> 後端（ASP.NET Core）在 [ChineseArtwork](https://github.com/AnthonyFuFu/ChineseArtwork)。

## 資料與字體授權

- Noto Serif TC：SIL Open Font License 1.1，見 `Resources/Fonts/OFL.txt`。字體檔只保留 Big5 用字以縮小體積
