//
//  GlyphService.swift
//  chinese_artwork
//
//  字形來源。目前沒有真實字帖圖片，imageURL 一律為 nil，畫面以宋體字代替；
//  接上後端時新增一個實作 GlyphService 的版本回傳圖片網址即可，畫面不必更動。
//

import Foundation

protocol GlyphService {
    /// 某個字可選的所有字形。
    func glyphs(for character: String) -> [Glyph]
}

struct PlaceholderGlyphService: GlyphService {
    private static let fonts: [(ScriptStyle, String)] = [
        (.seal, "小篆"), (.seal, "大篆"),
        (.clerical, "漢隸"), (.clerical, "曹魏隸"),
        (.cursive, "章草"), (.cursive, "今草"),
        (.cursive, "章草(2)"), (.cursive, "今草(2)"),
        (.cursive, "章草(3)"), (.cursive, "今草(3)"),
        (.cursive, "章草(4)"), (.cursive, "今草(4)"),
        (.regular, "魏碑"), (.regular, "唐楷"),
        (.running, "行楷"), (.running, "行草"),
    ]

    func glyphs(for character: String) -> [Glyph] {
        Self.fonts.map { category, fontName in
            Glyph(character: character, category: category, fontName: fontName, imageURL: nil)
        }
    }
}
