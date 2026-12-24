//
//  Article.swift
//  chinese_artwork
//
//  有詳細頁的文章（最新消息、精選專題）。
//

import SwiftUI

enum ArticleType: String {
    case event, news, exhibition, update

    var label: String {
        switch self {
        case .event: "活動"
        case .news: "消息"
        case .exhibition: "展覽"
        case .update: "更新"
        }
    }

    /// 標籤文字色（淺色、暗色調）。
    func color(isDark: Bool) -> Color {
        switch self {
        case .event: Color(hex: isDark ? 0xffb34d : 0xc56a00)
        case .news: Color(hex: isDark ? 0x5eaaff : 0x0a66d6)
        case .exhibition: Color(hex: isDark ? 0xd49af5 : 0x8e3fc0)
        case .update: Color(hex: isDark ? 0x5fd97f : 0x23863d)
        }
    }
}

struct Article: Identifiable, Hashable {
    let id: String
    let title: String
    let summary: String
    let type: ArticleType
    /// ISO 日期，例如 2023-12-15。
    let date: String
    /// Assets 裡的圖片名稱。
    let imageName: String?
    let linkText: String
    /// 內文段落。
    let body: [String]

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
