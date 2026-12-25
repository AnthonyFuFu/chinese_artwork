//
//  PaperLayout.swift
//  chinese_artwork
//
//  紙張的版面：只算位置，不管怎麼畫。座標單位與螢幕無關，畫面依需要整張縮放。
//  網站（paper.ts）與 Android（PaperLayout.kt）使用相同的數字，三邊要一起改。
//

import Foundation

struct PaperLayout {
    /// 一個字的位置；陣列順序即書寫順序。
    struct Cell {
        let frame: CGRect
        let label: String
    }

    /// 一張紙；春聯才有名稱與灑金。
    struct Sheet {
        let frame: CGRect
        var caption = ""
        /// 每一片金箔的頂點。
        var flakes: [[CGPoint]] = []
    }

    /// 一格的寬度。
    static let cell: CGFloat = 60
    /// 宣紙邊緣到格子的距離。
    private static let border: CGFloat = 12
    /// 春聯紙寬為字距的 1.4 倍，與常見的七言紙（17×104、23×115、32×180 公分）相近。
    private static let strip = cell * 1.4
    /// 天地：上下各留半個字，橫批則是左右。
    private static let margin = cell / 2
    private static let gap: CGFloat = 24
    /// 紙張名稱所佔的高度。
    private static let captionHeight: CGFloat = 22

    private(set) var size = CGSize.zero
    private(set) var sheets: [Sheet] = []
    private(set) var cells: [Cell] = []
    /// 落款用的空白格。
    private(set) var blanks: [CGRect] = []
    /// 無框時，每一列字的中心虛線；寬度為 0。
    private(set) var centerLines: [CGRect] = []

    init(_ settings: GridSettings) {
        switch (settings.paper, settings.couplet) {
        case (.grid, _): layOutGrid(settings)
        case (.couplet, .triple): layOutTriple(banner: settings.banner.rawValue)
        case (.couplet, .pair): layOutStrips(["上聯", "下聯"], length: 7, gap: Self.gap * 2)
        case (.couplet, .four): layOutStrips((1...settings.strips).map { "第 \($0) 幅" }, length: 4, gap: Self.gap)
        }
    }

    /// 直書由右至左，最左一列的下方可留白。
    private mutating func layOutGrid(_ settings: GridSettings) {
        let cellSize = CGSize(width: Self.cell, height: Self.cell * settings.ratio.rawValue)
        size = CGSize(
            width: CGFloat(settings.columns) * cellSize.width + Self.border * 2,
            height: CGFloat(settings.rows) * cellSize.height + Self.border * 2
        )
        sheets = [Sheet(frame: CGRect(origin: .zero, size: size))]
        for column in 0..<settings.columns {
            let x = size.width - Self.border - cellSize.width * CGFloat(column + 1)
            let filled = column == settings.columns - 1 ? settings.rows - settings.emptyRows : settings.rows
            for row in 0..<filled {
                let origin = CGPoint(x: x, y: Self.border + cellSize.height * CGFloat(row))
                cells.append(Cell(frame: CGRect(origin: origin, size: cellSize), label: "第 \(cells.count + 1) 格"))
            }
            let filledHeight = cellSize.height * CGFloat(filled)
            if settings.guide == .none {
                if settings.showsCenterLine, filled > 0 {
                    centerLines.append(CGRect(x: x + cellSize.width / 2, y: Self.border, width: 0, height: filledHeight))
                }
            } else if filled < settings.rows {
                let height = cellSize.height * CGFloat(settings.rows - filled)
                blanks.append(CGRect(x: x, y: Self.border + filledHeight, width: cellSize.width, height: height))
            }
        }
    }

    /// 並排的直幅，第一幅在最右邊。
    private mutating func layOutStrips(_ captions: [String], length: Int, gap: CGFloat) {
        size = CGSize(
            width: CGFloat(captions.count) * (Self.strip + gap) - gap,
            height: Self.stripLength(length) + Self.captionHeight
        )
        for (index, caption) in captions.enumerated() {
            addVerticalStrip(caption, length: length, x: size.width - Self.strip - CGFloat(index) * (Self.strip + gap), y: 0)
        }
    }

    /// 門型：上聯在右、下聯在左，橫批在上方由右至左。
    private mutating func layOutTriple(banner: Int) {
        let top = Self.captionHeight + Self.strip + Self.gap
        size = CGSize(width: Self.stripLength(banner), height: top + Self.stripLength(7) + Self.captionHeight)
        addVerticalStrip("上聯", length: 7, x: size.width - Self.strip, y: top)
        addVerticalStrip("下聯", length: 7, x: 0, y: top)
        addHorizontalStrip("橫批", length: banner, x: 0, y: Self.captionHeight)
    }

    private static func stripLength(_ length: Int) -> CGFloat { CGFloat(length) * cell + margin * 2 }

    private mutating func addVerticalStrip(_ caption: String, length: Int, x: CGFloat, y: CGFloat) {
        let frame = CGRect(x: x, y: y, width: Self.strip, height: Self.stripLength(length))
        addStrip(caption, frame: frame, length: length) { index in
            CGPoint(x: x + (Self.strip - Self.cell) / 2, y: y + Self.margin + Self.cell * CGFloat(index))
        }
    }

    private mutating func addHorizontalStrip(_ caption: String, length: Int, x: CGFloat, y: CGFloat) {
        let frame = CGRect(x: x, y: y, width: Self.stripLength(length), height: Self.strip)
        addStrip(caption, frame: frame, length: length) { index in
            CGPoint(x: frame.maxX - Self.margin - Self.cell * CGFloat(index + 1), y: y + (Self.strip - Self.cell) / 2)
        }
    }

    private mutating func addStrip(_ caption: String, frame: CGRect, length: Int, origin: (Int) -> CGPoint) {
        sheets.append(Sheet(frame: frame, caption: caption, flakes: Self.goldFlakes(in: frame, seed: sheets.count + 1)))
        for index in 0..<length {
            let cellFrame = CGRect(origin: origin(index), size: CGSize(width: Self.cell, height: Self.cell))
            cells.append(Cell(frame: cellFrame, label: "\(caption) 第 \(index + 1) 字"))
        }
    }

    /// 灑金：大小與形狀不規則的金箔碎片。以固定的種子產生，重畫時位置不變。
    private static func goldFlakes(in frame: CGRect, seed: Int) -> [[CGPoint]] {
        var state = seed * 7919
        func random() -> CGFloat {
            state = state * 16807 % 2147483647
            return CGFloat(state) / 2147483647
        }
        let corners = 5
        return (0..<Int((frame.width * frame.height / 340).rounded())).map { _ in
            let x = frame.minX + 3 + random() * (frame.width - 6)
            let y = frame.minY + 3 + random() * (frame.height - 6)
            let radius = 0.6 + 2.8 * pow(random(), 3) // 多數細小，偶爾幾片大的
            return (0..<corners).map { corner in
                let angle = (CGFloat(corner) + random() * 0.8) / CGFloat(corners) * .pi * 2
                let reach = radius * (0.5 + 0.7 * random())
                return CGPoint(x: x + cos(angle) * reach, y: y + sin(angle) * reach)
            }
        }
    }
}
