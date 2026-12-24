//
//  Artist.swift
//  chinese_artwork
//
//  藝術家。
//

import Foundation

enum ArtistPeriod: String, Decodable, CaseIterable {
    case ancient, modern, contemporary

    var label: String {
        switch self {
        case .ancient: "古代"
        case .modern: "近現代"
        case .contemporary: "當代"
        }
    }
}

struct Artist: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let period: ArtistPeriod
    /// 朝代與生卒年。
    let era: String?
    let field: String?
    let bio: String?
    let works: [String]
    let imagePath: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, period, era, field, bio, works
        case imagePath = "imageUrl"
    }

    var imageURL: URL? { APIClient.imageURL(imagePath) }
}
