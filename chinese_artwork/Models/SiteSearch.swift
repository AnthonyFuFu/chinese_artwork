//
//  SiteSearch.swift
//  chinese_artwork
//
//  站內搜尋：以關鍵字找藝術家與作品，規則與網站相同。
//

import Foundation

struct SiteSearch {
    /// 以空白分隔的關鍵字，每個都要出現。
    let terms: [String]

    init(_ text: String) {
        terms = Self.normalize(text).split(whereSeparator: \.isWhitespace).map(String.init)
    }

    func artists(in artists: [Artist]) -> [Artist] {
        matches(in: artists, name: \.name) { [$0.era, $0.field, $0.bio] + $0.works }
    }

    func artworks(in artworks: [Artwork]) -> [Artwork] {
        matches(in: artworks, name: \.title) { [$0.creator, $0.era, $0.categoryName, $0.medium, $0.collection] }
    }

    /// 名稱符合的排在前面。
    private func matches<Item>(in items: [Item], name: (Item) -> String, details: (Item) -> [String?]) -> [Item] {
        guard !terms.isEmpty else { return [] }
        let found = items.filter { contains(([name($0)] + details($0).compactMap(\.self)).joined(separator: " ")) }
        return found.filter { contains(name($0)) } + found.filter { !contains(name($0)) }
    }

    private func contains(_ text: String) -> Bool {
        let text = Self.normalize(text)
        return terms.allSatisfy { text.contains($0) }
    }

    /// 忽略大小寫，並視「台」「臺」為同一個字。
    private static func normalize(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "台", with: "臺")
    }
}
