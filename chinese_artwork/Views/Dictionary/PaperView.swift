//
//  PaperView.swift
//  chinese_artwork
//
//  把版面畫成一張紙：宣紙朱絲格，或紅紙灑金的春聯。
//

import SwiftUI

/// 蓋在紙上的一方印章與圖片網址。
struct SealImage {
    let place: PaperLayout.SealPlace
    let url: URL
}

struct PaperView: View {
    @Environment(\.palette) private var palette
    let layout: PaperLayout
    /// 索引即書寫順序，與 layout.cells 對應。
    let glyphs: [Glyph?]
    /// 落款的字形。
    let signature: [Glyph?]
    /// 落款每個字的位置，與 signature 對應；放不下的為 nil。
    let signatureCells: [PaperLayout.Cell?]
    let seals: [SealImage]
    let settings: GridSettings
    let scale: CGFloat

    private var isCouplet: Bool { settings.paper == .couplet }

    private var filledCount: Int {
        glyphs.prefix(layout.cells.count).count { $0 != nil }
            + zip(signatureCells, signature).count { $0.0 != nil && $0.1 != nil }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Canvas { context, _ in
                context.scaleBy(x: scale, y: scale)
                for sheet in layout.sheets { draw(sheet, in: &context) }
                if isCouplet { drawHalos(in: &context) } else { drawLines(in: &context) }
            }
            ForEach(seals, id: \.place.kind) { seal in
                let frame = seal.place.frame
                FittedSeal(url: seal.url, clearance: PaperLayout.sealClearance * scale)
                    .frame(width: frame.width * scale, height: frame.height * scale)
                    .position(x: frame.midX * scale, y: frame.midY * scale)
            }
            // 字寫在最上層
            characters(glyphs, in: layout.cells)
            characters(signature, in: signatureCells)
        }
        .frame(width: layout.size.width * scale, height: layout.size.height * scale)
        .clipped() // 印章四周的留白不超出紙張
        .animation(.smooth(duration: 0.45), value: [glyphs, signature])
        .compositingGroup()
        .shadow(color: .black.opacity(0.14), radius: 8, y: 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(settings.paper.label)，已填 \(filledCount) 個字")
    }

    private func characters(_ glyphs: [Glyph?], in cells: [PaperLayout.Cell?]) -> some View {
        ForEach(Array(zip(cells, glyphs).enumerated()), id: \.offset) { _, item in
            if let cell = item.0, let glyph = item.1 {
                GlyphImage(glyph: glyph, size: cell.frame.width * 0.9 * scale)
                    .id(glyph)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
                    .position(x: cell.frame.midX * scale, y: cell.frame.midY * scale)
            }
        }
    }

    private func draw(_ sheet: PaperLayout.Sheet, in context: inout GraphicsContext) {
        context.fill(Path(sheet.frame), with: .color(isCouplet ? Pigment.festive : Pigment.sheet))
        guard isCouplet else { return }

        var flakes = Path()
        for flake in sheet.flakes {
            flakes.addLines(flake)
            flakes.closeSubpath()
        }
        context.fill(flakes, with: .color(Pigment.goldLeaf.opacity(0.85)))

        // 橫批的名稱在上方，直幅在下方
        let isBanner = sheet.frame.width > sheet.frame.height
        context.draw(
            Text(sheet.caption).font(.brushFixed(size: 13)).foregroundStyle(palette.ink3),
            at: CGPoint(x: sheet.frame.midX, y: isBanner ? sheet.frame.minY - 12 : sheet.frame.maxY + 12)
        )
    }

    /// 每個字的位置有一圈淡金圓光。
    private func drawHalos(in context: inout GraphicsContext) {
        for cell in layout.cells {
            context.fill(Path(ellipseIn: cell.frame.insetBy(dx: 2, dy: 2)), with: .color(Pigment.goldLeaf.opacity(0.3)))
            context.stroke(Path(ellipseIn: cell.frame.insetBy(dx: 4.5, dy: 4.5)), with: .color(Pigment.goldLeaf.opacity(0.6)))
        }
    }

    private func drawLines(in context: inout GraphicsContext) {
        var guides = Path()
        var frames = Path()
        if settings.guide != .none {
            for cell in layout.cells {
                guides.addPath(GuideLines(style: settings.guide).path(in: cell.frame))
                frames.addRect(cell.frame)
            }
            for blank in layout.blanks { frames.addRect(blank) }
        }
        context.stroke(guides, with: .color(palette.seal.opacity(0.16)))
        context.stroke(frames, with: .color(palette.seal.opacity(0.55)))

        var centers = Path()
        for line in layout.centerLines {
            centers.move(to: line.origin)
            centers.addLine(to: CGPoint(x: line.minX, y: line.maxY))
        }
        context.stroke(centers, with: .color(palette.seal.opacity(0.5)), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
    }
}

/// 印章的圖片：維持長寬比置中，白底會融入紙張。
struct FittedSeal: View {
    let url: URL?
    /// 蓋在紙上時，四周多少距離內不畫線；nil 為不處理底下的線。
    var clearance: CGFloat?

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFit().blendMode(.multiply)
                    .background { if let clearance { Pigment.sheet.padding(-clearance) } }
            } else {
                Color.clear
            }
        }
    }
}
