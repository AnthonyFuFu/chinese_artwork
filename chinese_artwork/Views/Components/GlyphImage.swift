//
//  GlyphImage.swift
//  chinese_artwork
//
//  字帖上的一個字：有圖片就顯示圖片，沒有則以宋體字代替。
//

import SwiftUI

struct GlyphImage: View {
    let glyph: Glyph
    let size: CGFloat

    var body: some View {
        Group {
            if let url = glyph.imageURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFit().blendMode(.multiply)
                    } else if phase.error != nil {
                        fallback
                    } else {
                        ProgressView()
                    }
                }
            } else {
                fallback
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(glyph.character) \(glyph.fontName)")
    }

    private var fallback: some View {
        Text(glyph.character)
            .font(.brushFixed(size: size * 0.8))
            .foregroundStyle(Pigment.ink)
            .fixedSize()
    }
}

/// 格子的輔助線。
struct GuideLines: Shape {
    let style: GuideStyle

    func path(in rect: CGRect) -> Path {
        let fractions: [CGFloat] = style == .cross ? [0.5] : [1 / 3, 2 / 3]
        var path = Path()
        for fraction in fractions {
            let x = rect.minX + rect.width * fraction
            let y = rect.minY + rect.height * fraction
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        return path
    }
}

/// 米字格的兩條對角線。
struct DiagonalLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

/// 朱絲十字格裡的大字，用在字典每一列與部首的標題。
struct CharacterTile: View {
    @Environment(\.palette) private var palette
    let character: String
    var size: CGFloat = 56

    var body: some View {
        Text(character)
            .font(.brushFixed(size: size * 0.64))
            .foregroundStyle(palette.ink)
            .frame(width: size, height: size)
            .background {
                GuideLines(style: .cross).stroke(palette.seal.opacity(0.22), lineWidth: 1)
            }
            .background(palette.surfaceMuted)
            .overlay { Rectangle().strokeBorder(palette.seal.opacity(0.55), lineWidth: 1.5) }
            .accessibilityHidden(true)
    }
}
