//
//  Artwork.swift
//  chinese_artwork
//
//  藝術品。
//

import Foundation

/// 作品分類，由後端提供。
struct ArtworkCategory: Hashable {
    /// 分類代碼，用於封面配色。
    let code: String
    let label: String
}

struct Artwork: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    let categoryCode: String
    let categoryName: String
    /// 作者或窯口。
    let creator: String
    let era: String?
    let medium: String?
    let dimension: String?
    let collection: String?
    let imagePath: String?

    private enum CodingKeys: String, CodingKey {
        case id, title, categoryName, creator, era, medium, dimension, collection
        case categoryCode = "category"
        case imagePath = "imageUrl"
    }

    var category: ArtworkCategory { ArtworkCategory(code: categoryCode, label: categoryName) }
    var imageURL: URL? { APIClient.imageURL(imagePath) }

    /// 媒材（沒有時用尺寸）與典藏地，各佔一行。
    var details: String {
        [medium ?? dimension, collection.map { "\($0)藏" }].compactMap(\.self).joined(separator: "\n")
    }
}
