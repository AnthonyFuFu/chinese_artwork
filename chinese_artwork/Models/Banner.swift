//
//  Banner.swift
//  chinese_artwork
//
//  首頁輪播。
//

import Foundation

struct Banner: Identifiable, Hashable {
    /// 按鈕要帶使用者去的地方。
    enum Destination: Hashable {
        case article(id: String, collection: ArticleCollection)
        case artworks
    }

    let id: String
    let title: String
    let subtitle: String
    let description: String
    let buttonText: String
    let destination: Destination
}
