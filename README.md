# 藝術殿堂 chinese_artwork

「藝術殿堂」的 iOS App，以 SwiftUI 開發。內容與設計對應網站前端
[chinese-artwork](https://github.com/AnthonyFuFu/chinese-artwork)（Angular）。

## 功能

| 分頁 | 內容 |
| --- | --- |
| 首頁 | 輪播、最新消息、精選專題、會員列表；文章可點進詳細頁 |
| 藝術家 | 藝術家名錄，可依古代／近現代／當代篩選 |
| 藝術品 | 藝術品收藏，可依繪畫／書法／陶瓷／雕塑篩選 |
| 字典 | 輸入一句話，為每個字挑字形，排進直書的集字格 |
| 部首 | 康熙 214 部首、5,401 個常用字；收集要寫的字後帶到字典 |

右上角頭像可進入個人資料與帳號設定（七種色調、集字格預設值），右下角是客服對話。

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

## 專案結構

```
chinese_artwork/
├── Theme/       # 設計 token、七種色調、書法字體、背景與玻璃面板（對應網站的 tokens.css）
├── Models/      # 資料模型
├── Data/        # 示意資料：文章、藝術家、藝術品、輪播
├── Services/    # 字形來源、部首資料、頭像壓縮
├── Stores/      # 跨畫面共用的狀態：色調、帳號、查字、客服、分頁
├── Views/       # 各分頁畫面，共用元件在 Components/
└── Resources/   # radicals.json（部首與常用字）、Fonts/（Noto Serif TC）
```

## 目前是示意資料的部分

- **文章、藝術家、藝術品**：寫在 `Data/`，與網站內容相同，之後改接後端 API。
- **字形圖片**：尚無真實字帖，先以宋體字代替。接上後端時新增一個實作 `GlyphService`
  的版本回傳圖片網址，再換掉 `CharacterStore` 的預設值即可。
- **會員列表、客服回覆**：與網站相同，會員 API 尚未啟用，客服為模擬回覆。
- **個人資料、色調、集字格預設值**：存在這台裝置（UserDefaults）。

> 後端（ASP.NET Core）在 [ChineseArtwork](https://github.com/AnthonyFuFu/ChineseArtwork)。

## 資料與字體授權

- 部首與部首外筆畫：Unicode Unihan Database（kRSUnicode），© Unicode, Inc.，Unicode License v3
- Noto Serif TC：SIL Open Font License 1.1，見 `Resources/Fonts/OFL.txt`。字體檔只保留 Big5 用字以縮小體積
