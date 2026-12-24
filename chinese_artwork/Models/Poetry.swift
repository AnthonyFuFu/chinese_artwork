//
//  Poetry.swift
//  chinese_artwork
//
//  各朝代的詩詞：朝代 → 作者 → 詩詞。
//

import Foundation

struct Poem: Decodable, Identifiable, Hashable {
    let id: Int
    let title: String
    /// 一行一聯，詞曲以段落分行。
    let content: String
    let category: String?

    /// 帶到字典的文字；搜尋列只有一行，去掉換行。
    var queryText: String { content.filter { !$0.isWhitespace } }
}

struct Poet: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let courtesyName: String?
    let pseudonymName: String?
    let description: String?
    let poems: [Poem]

    /// 作者的字與號，例如「字太白，號青蓮居士」。
    var aliases: String {
        [courtesyName.map { "字\($0)" }, pseudonymName.map { "號\($0)" }].compactMap(\.self).joined(separator: "，")
    }
}

struct Dynasty: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let description: String?
    let authors: [Poet]
}
