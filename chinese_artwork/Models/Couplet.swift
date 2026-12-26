//
//  Couplet.swift
//  chinese_artwork
//
//  春聯；橫批與四字吉語只有一句，沒有下聯。
//

import Foundation

struct Couplet: Decodable, Identifiable, Hashable {
    /// 這個類別的，可以搭配其他春聯。
    static let bannerType = "橫批"

    let id: Int
    /// 七言春聯、馬年春聯、橫批、吉語等。
    let type: String
    let upper: String
    let lower: String?
    /// 原本搭配的橫批。
    let banner: String?
    let note: String?

    /// 橫批：先用選的，沒有選就用這副春聯原本搭配的；只有一句的不加。
    func banner(with chosen: String?) -> String {
        lower == nil ? "" : chosen ?? banner ?? ""
    }

    /// 帶到字典的文字；順序與春聯紙上的格子相同：上聯、下聯、橫批。
    func queryText(with chosen: String?) -> String {
        upper + (lower ?? "") + banner(with: chosen)
    }

    /// 放得下這副春聯的紙。
    func paper(from settings: GridSettings, with chosen: String?) -> GridSettings {
        let banner = banner(with: chosen)
        var paper = settings
        paper.paper = .couplet
        if lower == nil {
            paper.couplet = .four
            paper.strips = 1
        } else if banner.isEmpty {
            paper.couplet = .pair
        } else {
            paper.couplet = .triple
            paper.banner = BannerLength(rawValue: banner.count) ?? .four
        }
        return paper
    }
}
