//
//  CharacterStore.swift
//  chinese_artwork
//
//  正在查的字與每個字選定的字形。
//  字典頁與部首頁共用，兩頁切換時會保留。
//

import Foundation
import Observation

@Observable
final class CharacterStore {
    /// 要查的文字，可包含標點；只有漢字會被列出。
    var query = ""

    /// 勾選的書體，空集合代表全部。
    private(set) var categories: Set<ScriptStyle> = []

    /// 每一列選到的字形，第 N 列固定對應集字格的第 N 格。
    private var savedSelections: [Glyph?] = []

    @ObservationIgnored private let glyphService: GlyphService

    init(glyphService: GlyphService = PlaceholderGlyphService()) {
        self.glyphService = glyphService
    }

    var characters: [String] { splitHan(query) }

    /// 依書體篩選後的結果；只影響清單，不影響已填進集字格的字。
    var results: [CharacterResult] {
        characters.enumerated().map { index, character in
            let glyphs = glyphService.glyphs(for: character)
            return CharacterResult(
                index: index,
                character: character,
                glyphs: categories.isEmpty ? glyphs : glyphs.filter { categories.contains($0.category) }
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

    func select(_ glyph: Glyph, at index: Int) {
        var current = selections
        guard current.indices.contains(index) else { return }
        current[index] = glyph
        savedSelections = current
    }

    func toggle(_ category: ScriptStyle) {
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
