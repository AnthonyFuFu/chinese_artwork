//
//  SitePage.swift
//  chinese_artwork
//
//  說明頁：關於、聯繫、隱私與條款。文字在 Resources/site_pages.json，與網站、Android 使用同一份。
//

import Foundation

struct SitePage: Decodable, Hashable, Identifiable {
    struct Section: Decodable, Hashable {
        let heading: String
        let paragraphs: [String]
        let links: [Link]
    }

    struct Link: Decodable, Hashable {
        let label: String
        let url: URL

        /// 開啟 App 裡的意見回報，其他用瀏覽器開啟。
        var opensFeedback: Bool { url.absoluteString == "feedback" }
    }

    let id: String
    let title: String
    let lead: String
    let sections: [Section]

    static let all: [SitePage] = {
        guard let url = Bundle.main.url(forResource: "site_pages", withExtension: "json"),
              let pages = try? JSONDecoder().decode([SitePage].self, from: Data(contentsOf: url))
        else {
            assertionFailure("site_pages.json 不存在或格式不符")
            return []
        }
        return pages
    }()
}
