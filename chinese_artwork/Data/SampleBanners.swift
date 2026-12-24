//
//  SampleBanners.swift
//  chinese_artwork
//
//  首頁輪播內容，與網站相同。
//  網站按鈕連往尚未建立的頁面，這裡先指向 App 內最相關的內容。
//

import Foundation

extension Banner {
    static let samples: [Banner] = [
        Banner(
            id: "1",
            title: "探索藝術的奧秘",
            subtitle: "2024 年春季特展",
            description: "來自世界各地的藝術珍品，帶您穿越時空，體驗不同文化的藝術魅力。",
            buttonText: "立即探索",
            destination: .article(id: "2", collection: .featured)
        ),
        Banner(
            id: "2",
            title: "藝術教育新視野",
            subtitle: "為下一代創造更多可能",
            description: "我們提供多樣化的藝術課程，啟發創造力，培養藝術思維。",
            buttonText: "了解更多",
            destination: .article(id: "1", collection: .news)
        ),
        Banner(
            id: "3",
            title: "數字藝術展",
            subtitle: "科技與藝術的完美融合",
            description: "探索當代藝術家如何運用先進技術創造令人驚嘆的數字藝術作品。",
            buttonText: "預約參觀",
            destination: .artworks
        ),
    ]
}
