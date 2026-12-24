//
//  Radical.swift
//  chinese_artwork
//
//  康熙部首與字典收錄的所屬字。
//

import Foundation

struct Radical: Decodable, Identifiable, Hashable {
    /// 同一「部首外筆畫數」的字。
    struct Group: Decodable, Hashable, Identifiable {
        let strokes: Int
        let characters: [String]

        var id: Int { strokes }
        var label: String { strokes == 0 ? "部首本字" : "加 \(strokes) 畫" }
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

/// 214 部首，依筆畫分組並可反查；後端已按康熙部首順序排列。
struct RadicalIndex {
    let radicals: [Radical]
    let strokeGroups: [RadicalStrokeGroup]

    init(radicals: [Radical]) {
        self.radicals = radicals
        strokeGroups = Dictionary(grouping: radicals, by: \.strokes)
            .map { RadicalStrokeGroup(strokes: $0.key, radicals: $0.value) }
            .sorted { $0.strokes < $1.strokes }
    }

    /// 反查一個字的部首。
    func radical(containing character: String) -> Radical? {
        radicals.first { $0.contains(character) }
    }
}
