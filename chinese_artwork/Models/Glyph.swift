//
//  Glyph.swift
//  chinese_artwork
//
//  書法字典的字形。
//

import Foundation

/// 書體分類。
enum ScriptStyle: String, CaseIterable, Identifiable {
    case seal = "篆書"
    case clerical = "隸書"
    case cursive = "草書"
    case regular = "楷書"
    case running = "行書"

    var id: String { rawValue }
}

/// 某個字的一種字形。
struct Glyph: Identifiable, Hashable {
    let character: String
    let category: ScriptStyle
    let fontName: String
    /// 字帖圖片；nil 時以宋體字代替。
    let imageURL: URL?

    /// 同一個字之內不重複。
    var id: String { fontName }
}

/// 搜尋文字中的一個字，以及可選的字形。
struct CharacterResult: Identifiable {
    /// 第幾個字；重複的字靠索引區分。
    let index: Int
    let character: String
    let glyphs: [Glyph]

    var id: String { "\(index)-\(character)" }
}

/// 取出文字中的漢字，保留順序與重複；標點、空白與其他文字略過。
func splitHan(_ text: String) -> [String] {
    text.matches(of: #/\p{Script=Han}/#).map { String($0.output) }
}
