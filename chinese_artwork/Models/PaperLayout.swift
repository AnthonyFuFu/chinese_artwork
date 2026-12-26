//
//  PaperLayout.swift
//  chinese_artwork
//
//  紙張的版面：只算位置，不管怎麼畫。座標單位與螢幕無關，畫面依需要整張縮放。
//  網站（paper.ts）與 Android（PaperLayout.kt）使用相同的數字，三邊要一起改。
//

import CoreGraphics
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

    /// 一方印章的外框；圖片依比例縮放，置中放在框裡。
    struct SealPlace {
        let kind: SealKind
        let frame: CGRect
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
    /// 落款一個字的大小。
    private static let small: CGFloat = 24
    /// 落款兩行中心的距離，只比一個字寬一點。
    private static let linePitch: CGFloat = 26
    /// 印章的寬度；紙邊到格線是 12，蓋在格線上才不會超出紙張。
    private static let seal: CGFloat = 22
    /// 引首章與壓角章常是長方形，最高到寬度的 1.5 倍。
    private static let tallSeal = seal * 1.5
    /// 印章四周不畫線的距離；印章寬以 1.2 公分計，約 0.3 公分，落款兩方章之間也剛好不留線。
    static let sealClearance = seal / 4
    /// 落款最後一個字到印章的距離。
    private static let sealMargin: CGFloat = 5
    /// 紙張名稱所佔的高度。
    private static let captionHeight: CGFloat = 22

    private(set) var size = CGSize.zero
    private(set) var sheets: [Sheet] = []
    private(set) var cells: [Cell] = []
    /// 還沒有開啟落款時，留給落款的空白格。
    private(set) var blanks: [CGRect] = []
    /// 無框的字與落款，每一行的中心虛線；寬度為 0。
    private(set) var centerLines: [CGRect] = []
    /// 落款每一行的小字位置，順序即書寫順序；沒有開啟落款時為空陣列。
    private(set) var signature: [[Cell]] = []
    /// 落款每一行的範圍，寬度為 0、位於中心。
    private var signatureLines: [CGRect] = []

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
            } else if filled < settings.rows, !settings.signature {
                let height = cellSize.height * CGFloat(settings.rows - filled)
                blanks.append(CGRect(x: x, y: Self.border + filledHeight, width: cellSize.width, height: height))
            }
        }
        if settings.signature {
            let height = cellSize.height * CGFloat(settings.emptyRows)
            let area = CGRect(x: Self.border, y: size.height - Self.border - height, width: cellSize.width, height: height)
            layOutSignature(settings, in: area)
        }
    }

    /// 落款寫在空白行裡，由右至左；第二行的開頭比第一行低半個字，第一行則早一個字結束。
    private mutating func layOutSignature(_ settings: GridSettings, in area: CGRect) {
        let lines = settings.signatureLines.rawValue
        for line in 0..<lines {
            let center = area.midX + Self.linePitch * (CGFloat(lines - 1) / 2 - CGFloat(line))
            let top = Self.small / 2 * CGFloat(line + 1)
            let height = max(0, area.height - top - (line < lines - 1 ? Self.small : 0))
            let count = Int(height / Self.small)
            signatureLines.append(CGRect(x: center, y: area.minY + top, width: 0, height: height))
            signature.append((0..<count).map { index in
                let origin = CGPoint(x: center - Self.small / 2, y: area.minY + top + Self.small * CGFloat(index))
                return Cell(
                    frame: CGRect(origin: origin, size: CGSize(width: Self.small, height: Self.small)),
                    label: lines == 1 ? "落款 第 \(index + 1) 字" : "落款 第 \(line + 1) 行 第 \(index + 1) 字"
                )
            })
            if settings.showsSignatureLine, count > 0 {
                centerLines.append(CGRect(x: center, y: area.minY + top, width: 0, height: Self.small * CGFloat(count)))
            }
        }
    }

    /// 落款每個字的位置，依書寫順序；lengths 為每一行的字數，放不下的字為 nil。
    func placeSignature(_ lengths: [Int]) -> [Cell?] {
        lengths.enumerated().flatMap { line, length in
            (0..<length).map { index -> Cell? in
                guard line < signature.count, index < signature[line].count else { return nil }
                return signature[line][index]
            }
        }
    }

    /// 印章的位置。引首章蓋在最右邊格線上、第 1 與第 2 格的交界，壓角章在倒數第 2 與第 3 格的交界；
    /// 落款章與姓名章依序接在落款的字後面，相隔半方印章，這一行放不下就換到下一行。
    /// available 為有圖片的印章，lengths 為落款每一行的字數；放不下的印章不會出現在結果裡。
    func placeSeals(_ settings: GridSettings, available: Set<SealKind>, lengths: [Int]) -> [SealPlace] {
        guard settings.paper == .grid, settings.stampsSeals else { return [] }
        var places: [SealPlace] = []
        for (kind, row) in [(SealKind.opening, 1), (.corner, settings.rows - 2)] {
            guard available.contains(kind), row >= 1, row < settings.rows else { continue }
            let center = Self.border + Self.cell * settings.ratio.rawValue * CGFloat(row)
            if places.contains(where: { $0.frame.midY == center }) { continue } // 只有三行時，兩方章會在同一點
            places.append(SealPlace(kind: kind, frame: CGRect(
                x: size.width - Self.border - Self.seal / 2, y: center - Self.tallSeal / 2,
                width: Self.seal, height: Self.tallSeal
            )))
        }

        let signed = placeSignature(lengths)
        let written = signed.compactMap { $0 }
        guard !signatureLines.isEmpty, written.count == signed.count else { return places }
        var line = 0
        var y = signatureLines[0].minY
        if let last = written.last?.frame {
            line = signatureLines.firstIndex { $0.minX == last.midX } ?? 0
            y = last.maxY + Self.sealMargin
        }
        for kind in [SealKind.studio, .name] where available.contains(kind) {
            if y + Self.seal > signatureLines[line].maxY {
                line += 1
                guard line < signatureLines.count, signatureLines[line].height >= Self.seal else { break }
                y = signatureLines[line].minY
            }
            let origin = CGPoint(x: signatureLines[line].minX - Self.seal / 2, y: y)
            places.append(SealPlace(kind: kind, frame: CGRect(origin: origin, size: CGSize(width: Self.seal, height: Self.seal))))
            y += Self.seal * 1.5
        }
        return places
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
