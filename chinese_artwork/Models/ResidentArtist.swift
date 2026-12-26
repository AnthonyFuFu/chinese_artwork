//
//  ResidentArtist.swift
//  chinese_artwork
//
//  駐站藝術家：在後台公開自己的藝術家，會員可以直接傳訊息。
//

import Foundation

struct ResidentArtist: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let courtesyName: String?
    let pseudonymName: String?
    let bio: String?
    let imageUrl: String?
    let works: [ResidentWork]

    /// 「字子墨，號山河居士」；都沒有時為空字串。
    var styleNames: String {
        [courtesyName.map { "字\($0)" }, pseudonymName.map { "號\($0)" }].compactMap { $0 }.joined(separator: "，")
    }

    var worksSummary: String {
        let forSale = works.filter { $0.sale == .available }.count
        if works.isEmpty { return "還沒有展示作品" }
        return forSale > 0 ? "\(works.count) 件作品，\(forSale) 件販售中" : "\(works.count) 件作品"
    }
}

struct ResidentWork: Decodable, Identifiable, Hashable {
    enum Sale: String, Decodable {
        case available, sold, none
    }

    let id: Int
    let title: String
    let description: String
    let category: String
    let style: String
    let dimension: String?
    let year: Int?
    /// 新臺幣；沒有在販售時為 nil。
    let price: Double?
    let sale: Sale
    let images: [String]

    var details: String {
        [category, style, year.map { String($0) }].compactMap { $0 }.joined(separator: "・")
    }

    /// 例如 NT$ 12,800.5。
    var formattedPrice: String? {
        price.map { "NT$ " + $0.formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: "en_US"))) }
    }
}
