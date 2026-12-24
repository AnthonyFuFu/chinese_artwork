//
//  Radical.swift
//  chinese_artwork
//
//  康熙部首與所屬常用字。
//

import Foundation

struct Radical: Decodable, Identifiable, Hashable {
    /// 同一「部首外筆畫數」的常用字。
    struct Group: Decodable, Hashable, Identifiable {
        let strokes: Int
        let characters: [String]

        var id: Int { strokes }
        var label: String { strokes == 0 ? "部首本字" : "加 \(strokes) 畫" }

        private enum CodingKeys: CodingKey { case strokes, characters }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            strokes = try container.decode(Int.self, forKey: .strokes)
            characters = try container.decode(String.self, forKey: .characters).map(String.init)
        }
    }

    let radical: String
    /// 作偏旁時的變形，例如 水 → 氵；沒有則為空字串。
    let variants: String
    let strokes: Int
    let groups: [Group]

    var id: String { radical }
    var count: Int { groups.reduce(0) { $0 + $1.characters.count } }

    /// 是否為這個部首本身、它的變形，或所屬的字。
    func contains(_ character: String) -> Bool {
        radical == character
            || variants.contains(character)
            || groups.contains { $0.characters.contains(character) }
    }
}

/// 筆畫數相同的部首。
struct RadicalStrokeGroup: Identifiable {
    let strokes: Int
    let radicals: [Radical]

    var id: Int { strokes }

    var label: String {
        let digits = ["", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        return (strokes >= 10 ? "十" : "") + digits[strokes % 10] + "畫"
    }
}
