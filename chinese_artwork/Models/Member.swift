//
//  Member.swift
//  chinese_artwork
//
//  個人資料與集字格設定。
//

import Foundation

struct Member: Codable, Equatable {
    var displayName = "李小明"
    var fullName = "李小明"
    var email = "xiaoming.li@example.com"
    /// 256×256 的 JPEG；沒有則顯示名字首字。
    var avatar: Data?
}

/// 紙張：集字格（宣紙）或春聯（紅紙）。
enum PaperKind: String, Codable, CaseIterable, Identifiable {
    case grid, couplet

    var id: String { rawValue }
    var label: String { self == .grid ? "集字格" : "春聯" }
}

/// 集字格的格內輔助線；none 為無框，也沒有格線。
enum GuideStyle: String, Codable, CaseIterable, Identifiable {
    case cross, nine, none

    var id: String { rawValue }

    var label: String {
        switch self {
        case .cross: "十字格"
        case .nine: "九宮格"
        case .none: "無框"
        }
    }
}

/// 春聯樣式：三聯式、二聯式（七言）、四字。
enum CoupletKind: String, Codable, CaseIterable, Identifiable {
    case triple, pair, four

    var id: String { rawValue }

    var label: String {
        switch self {
        case .triple: "三聯"
        case .pair: "二聯"
        case .four: "四字"
        }
    }
}

/// 橫批字數。
enum BannerLength: Int, Codable, CaseIterable, Identifiable {
    case four = 4
    case seven = 7

    var id: Int { rawValue }
    var label: String { "\(rawValue) 字" }
}

/// 格子比例（寬:高），原始值為高度相對於寬度的倍數。
enum CellRatio: Double, Codable, CaseIterable, Identifiable {
    case square = 1
    case tall = 1.5
    case double = 2

    var id: Double { rawValue }

    var label: String {
        switch self {
        case .square: "1:1"
        case .tall: "1:1.5"
        case .double: "1:2"
        }
    }
}

/// 集字格與春聯的設定。集字格直書由右至左，最左一列的下方可留白（落款）。
struct GridSettings: Codable, Equatable {
    static let columnRange = 1...12
    static let rowRange = 1...50
    static let stripRange = 1...8

    var paper = PaperKind.grid

    var columns = 4
    var rows = 8 {
        didSet { emptyRows = min(emptyRows, rows) }
    }
    var emptyRows = 4
    var guide = GuideStyle.cross
    /// 無框時是否畫中心虛線。
    var showsCenterLine = true
    var ratio = CellRatio.square

    var couplet = CoupletKind.triple
    var banner = BannerLength.four
    /// 四字春聯的幅數。
    var strips = 4

    init() {}

    /// 舊版存的設定沒有新項目，缺少的沿用預設值。
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        paper = try values.decodeIfPresent(PaperKind.self, forKey: .paper) ?? paper
        columns = try values.decodeIfPresent(Int.self, forKey: .columns) ?? columns
        rows = try values.decodeIfPresent(Int.self, forKey: .rows) ?? rows
        emptyRows = try values.decodeIfPresent(Int.self, forKey: .emptyRows) ?? emptyRows
        guide = try values.decodeIfPresent(GuideStyle.self, forKey: .guide) ?? guide
        showsCenterLine = try values.decodeIfPresent(Bool.self, forKey: .showsCenterLine) ?? showsCenterLine
        ratio = try values.decodeIfPresent(CellRatio.self, forKey: .ratio) ?? ratio
        couplet = try values.decodeIfPresent(CoupletKind.self, forKey: .couplet) ?? couplet
        banner = try values.decodeIfPresent(BannerLength.self, forKey: .banner) ?? banner
        strips = try values.decodeIfPresent(Int.self, forKey: .strips) ?? strips
    }
}
