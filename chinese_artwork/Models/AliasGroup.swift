//
//  AliasGroup.swift
//  chinese_artwork
//
//  指同一段時間的雅稱。
//

import Foundation

struct AliasGroup: Decodable, Identifiable, Hashable {
    struct Alias: Decodable, Identifiable, Hashable {
        let name: String
        let note: String?

        var id: String { name }
    }

    /// 農曆月份（一月），或季節、其他。
    let period: String
    /// 所指的時間：一月、一月節氣、一月初一、春季。
    let title: String
    let names: [Alias]

    var id: String { title }
}
