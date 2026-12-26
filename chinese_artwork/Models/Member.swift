//
//  Member.swift
//  chinese_artwork
//
//  個人資料與集字格設定。
//

import Foundation

/// 登入中的帳號，會員與藝術家共用；圖片是後端的路徑，沒有時為 nil。
struct Member: Decodable, Equatable, Identifiable {
    enum Kind: String, Decodable {
        case member, artist

        var label: String { self == .artist ? "藝術家" : "會員" }
    }

    let kind: Kind
    let account: String
    let name: String
    let email: String
    /// 藝術家的貢獻以姓名統計，不能自行改名。
    let canRename: Bool
    let avatarUrl: String?
    let seals: Seals

    /// 會員與藝術家可能有相同的帳號名稱。
    var id: String { "\(kind.rawValue):\(account)" }

    struct Seals: Decodable, Equatable {
        let opening: String?
        let corner: String?
        let studio: String?
        let name: String?

        subscript(kind: SealKind) -> String? {
            switch kind {
            case .opening: opening
            case .corner: corner
            case .studio: studio
            case .name: name
            }
        }
    }
}

/// 四種印章；原始值是後端 API 的名稱。
enum SealKind: String, CaseIterable, Identifiable {
    case opening, corner, studio, name

    var id: String { rawValue }

    var label: String {
        switch self {
        case .opening: "引首章"
        case .corner: "壓角章"
        case .studio: "落款章"
        case .name: "姓名章"
        }
    }

    var hint: String {
        switch self {
        case .opening: "第 1、2 格之間的右側"
        case .corner: "倒數第 2、3 格之間的右側"
        case .studio: "齋號或字號，在落款的最後"
        case .name: "在落款章的下方"
        }
    }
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

/// 落款的行數。
enum SignatureLines: Int, Codable, CaseIterable, Identifiable {
    case one = 1
    case two = 2

    var id: Int { rawValue }
    var label: String { self == .one ? "一行" : "二行" }
}

/// 落款的文字只有一串，以斜線分成第一行與第二行。
enum SignatureText {
    private static let lineBreak: Character = "/"

    /// 沒有斜線時全部是第一行。
    static func split(_ text: String) -> (first: String, second: String) {
        let first = text.prefix { $0 != lineBreak }
        return (String(first), text.dropFirst(first.count).filter { $0 != lineBreak })
    }

    static func join(_ first: String, _ second: String) -> String {
        let lines = [first, second].map { $0.filter { $0 != lineBreak }.trimmingCharacters(in: .whitespacesAndNewlines) }
        return lines[1].isEmpty ? lines[0] : lines[0] + String(lineBreak) + lines[1]
    }

    /// 每一行的字數；沒有開啟落款時為空陣列。
    static func lengths(of text: String, _ settings: GridSettings) -> [Int] {
        guard settings.hasSignature else { return [] }
        let (first, second) = split(text)
        return settings.signatureLines == .two ? [splitHan(first).count, splitHan(second).count] : [splitHan(text).count]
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

    /// 在空白行寫落款的小字；還沒有留空白時先留幾行。
    var signature = false {
        didSet {
            if signature, emptyRows == 0 { emptyRows = min(GridSettings().emptyRows, rows) }
        }
    }
    var signatureLines = SignatureLines.one
    /// 落款沒有格子，只能選擇是否畫中心虛線。
    var showsSignatureLine = true
    /// 蓋上登入帳號的印章。
    var stampsSeals = true

    var couplet = CoupletKind.triple
    var banner = BannerLength.four
    /// 四字春聯的幅數。
    var strips = 4

    /// 春聯沒有落款。
    var hasSignature: Bool { paper == .grid && signature }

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
        signature = try values.decodeIfPresent(Bool.self, forKey: .signature) ?? signature
        signatureLines = try values.decodeIfPresent(SignatureLines.self, forKey: .signatureLines) ?? signatureLines
        showsSignatureLine = try values.decodeIfPresent(Bool.self, forKey: .showsSignatureLine) ?? showsSignatureLine
        stampsSeals = try values.decodeIfPresent(Bool.self, forKey: .stampsSeals) ?? stampsSeals
        couplet = try values.decodeIfPresent(CoupletKind.self, forKey: .couplet) ?? couplet
        banner = try values.decodeIfPresent(BannerLength.self, forKey: .banner) ?? banner
        strips = try values.decodeIfPresent(Int.self, forKey: .strips) ?? strips
    }
}
