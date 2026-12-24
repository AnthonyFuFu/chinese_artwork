//
//  Article.swift
//  chinese_artwork
//
//  有詳細頁的文章（最新消息、精選專題）。
//

import Foundation

enum ArticleType: String, Decodable {
    case event, news, exhibition, update

    var label: String {
        switch self {
        case .event: "活動"
        case .news: "消息"
        case .exhibition: "展覽"
        case .update: "更新"
        }
    }
}

struct Article: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let summary: String
    let type: ArticleType
    /// ISO 日期，例如 2023-12-15。
    let date: String
    let imagePath: String?
    let linkText: String?
    /// 內文段落。
    let body: [String]

    private enum CodingKeys: String, CodingKey {
        case id, title, type, date, linkText, body
        case summary = "content"
        case imagePath = "imageUrl"
    }

    var imageURL: URL? { APIClient.imageURL(imagePath) }

    /// 顯示用日期，例如 2023年12月15日。
    var formattedDate: String {
        let parts = date.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return date }
        return "\(parts[0])年\(parts[1])月\(parts[2])日"
    }
}

/// 文章所屬的欄位；兩個欄位目前共用同一份文章。
enum ArticleCollection: Hashable {
    case news, featured

    var label: String {
        switch self {
        case .news: "最新消息"
        case .featured: "精選專題"
        }
    }
}
