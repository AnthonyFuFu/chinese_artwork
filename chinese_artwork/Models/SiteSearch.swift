//
//  SiteSearch.swift
//  chinese_artwork
//
//  站內搜尋：以關鍵字找藝術家、作品、春聯與雅稱，規則與網站相同。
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

    /// 上下聯、橫批或備註符合的春聯；type 為 nil 時不限類別，沒有關鍵字則全部列出。
    func couplets(in couplets: [Couplet], type: String?) -> [Couplet] {
        couplets.filter {
            (type == nil || $0.type == type)
                && contains([$0.upper, $0.lower, $0.banner, $0.note].compactMap(\.self).joined(separator: " "))
        }
    }

    /// 雅稱、備註或所指的時間符合的雅稱，沒有符合的組別不列出。
    func aliases(in groups: [AliasGroup]) -> [AliasGroup] {
        groups.compactMap { group in
            let names = group.names.filter { alias in
                contains([group.title, alias.name, alias.note ?? ""].joined(separator: " "))
            }
            return names.isEmpty ? nil : AliasGroup(period: group.period, title: group.title, names: names)
        }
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
