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

/// 集字格的格內輔助線。
enum GuideStyle: String, Codable, CaseIterable, Identifiable {
    case cross, nine

    var id: String { rawValue }
    var label: String { self == .cross ? "十字格" : "九宮格" }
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

/// 集字格設定。直書由右至左，最左一列的下方可留白（落款）。
struct GridSettings: Codable, Equatable {
    static let columnRange = 1...12
    static let rowRange = 1...50

    var columns = 4
    var rows = 8 {
        didSet { emptyRows = min(emptyRows, rows) }
    }
    var emptyRows = 4
    var guide = GuideStyle.cross
    var ratio = CellRatio.square

    /// 可填字的格數。
    var capacity: Int { columns * rows - emptyRows }

    /// 某一列（0 為最右列）可填字的行數。
    func filledRows(inColumn column: Int) -> Int {
        column == columns - 1 ? rows - emptyRows : rows
    }
}
