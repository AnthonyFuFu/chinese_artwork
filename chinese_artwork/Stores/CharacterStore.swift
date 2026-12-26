//
//  CharacterStore.swift
//  chinese_artwork
//
//  正在查的字與每個字選定的字形。
//  字典、部首、詩詞、春聯與雅稱共用，切換時會保留。
//

import Foundation
import Observation

@Observable
final class CharacterStore {
    /// 後端一次最多查詢的字數。
    private static let batchSize = 300

    /// 要查的文字，可包含標點；只有漢字會被列出。
    var query = ""

    /// 勾選的書體，空集合代表全部。
    private(set) var categories: Set<String> = []

    /// 查詢失敗的原因。
    private(set) var failure: String?

    /// 查過的字；字典沒有收錄的字為空陣列。
    private var glyphs: [String: [Glyph]] = [:]

    /// 每一列選到的字形，第 N 列固定對應集字格的第 N 格。
    private var savedSelections: [Glyph?] = []

    var characters: [String] { splitHan(query) }

    /// 目前文字的字形是否都查好了。
    var isReady: Bool { characters.allSatisfy { glyphs[$0] != nil } }

    /// 依書體篩選後的結果；只影響清單，不影響已填進集字格的字。
    var results: [CharacterResult] {
        characters.enumerated().map { index, character in
            let all = glyphs[character] ?? []
            return CharacterResult(
                index: index,
                character: character,
                glyphs: categories.isEmpty ? all : all.filter { categories.contains($0.category) }
            )
        }
    }

    /// 改變搜尋文字後，只有同位置且同一個字的選擇仍然有效。
    var selections: [Glyph?] {
        characters.enumerated().map { index, character in
            guard savedSelections.indices.contains(index), savedSelections[index]?.character == character else { return nil }
            return savedSelections[index]
        }
    }

    /// 向後端查詢還沒查過的字。
    func loadGlyphs() async {
        failure = nil
        let missing = Set(characters).filter { glyphs[$0] == nil }.sorted()
        for start in stride(from: 0, to: missing.count, by: Self.batchSize) {
            let batch = missing[start..<min(start + Self.batchSize, missing.count)]
            do {
                let entries: [CharacterEntry] = try await APIClient.get(
                    "dictionary/characters",
                    query: [URLQueryItem(name: "q", value: batch.joined())]
                )
                for character in batch { glyphs[character] = [] }
                for entry in entries { glyphs[entry.character] = entry.glyphs }
            } catch {
                // 查詢途中又換了文字時會被取消，由新的查詢接手
                if !Task.isCancelled { failure = reason(for: error) }
                return
            }
        }
    }

    func select(_ glyph: Glyph, at index: Int) {
        var current = selections
        guard current.indices.contains(index) else { return }
        current[index] = glyph
        savedSelections = current
    }

    func toggle(_ category: String) {
        categories.formSymmetricDifference([category])
    }

    // MARK: - 部首頁「要寫的字」

    func append(_ character: String) {
        query = characters.joined() + character
    }

    func remove(at index: Int) {
        var current = characters
        guard current.indices.contains(index) else { return }
        current.remove(at: index)
        query = current.joined()
    }

    func clear() {
        query = ""
    }
}

/// 後端回傳的一個字與它的字形。
private struct CharacterEntry: Decodable {
    struct Font: Decodable {
        let category: String
        let fontName: String
        let imageUrl: String
    }

    let character: String
    let fonts: [Font]

    var glyphs: [Glyph] {
        fonts.map {
            Glyph(character: character, category: $0.category, fontName: $0.fontName, imageURL: APIClient.imageURL($0.imageUrl))
        }
    }
}
