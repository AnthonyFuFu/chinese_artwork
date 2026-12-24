//
//  Artist.swift
//  chinese_artwork
//
//  藝術家。
//

import Foundation

enum ArtistPeriod: CaseIterable, Hashable {
    case ancient, modern, contemporary

    var label: String {
        switch self {
        case .ancient: "古代"
        case .modern: "近現代"
        case .contemporary: "當代"
        }
    }
}

struct Artist: Identifiable, Hashable {
    let id: String
    let name: String
    let period: ArtistPeriod
    /// 朝代與生卒年。
    let era: String
    let field: String
    let bio: String
    let works: [String]
}
