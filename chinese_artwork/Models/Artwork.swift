//
//  Artwork.swift
//  chinese_artwork
//
//  藝術品。
//

import Foundation

enum ArtworkCategory: CaseIterable, Hashable {
    case painting, calligraphy, ceramics, sculpture

    var label: String {
        switch self {
        case .painting: "繪畫"
        case .calligraphy: "書法"
        case .ceramics: "陶瓷"
        case .sculpture: "雕塑"
        }
    }
}

struct Artwork: Identifiable, Hashable {
    let id: String
    let title: String
    let category: ArtworkCategory
    /// 作者或窯口。
    let creator: String
    let era: String
    let medium: String
    let collection: String
}
