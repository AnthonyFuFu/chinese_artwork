//
//  CharacterRow.swift
//  chinese_artwork
//
//  一個字與它的各種字形，左右滑動挑選。
//

import SwiftUI

struct CharacterRow: View {
    @Environment(\.palette) private var palette
    let result: CharacterResult
    /// 在紙上的位置，例如「第 1 格」「上聯 第 1 字」；nil 代表放不下。
    let position: String?
    let selectedID: Glyph.ID?
    /// 是否正以書體篩選，用於沒有字形時的說明。
    let isFiltered: Bool
    let onSelect: (Glyph) -> Void
    @State private var tileWidth = GlyphTile.maxWidth

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                CharacterTile(character: result.character)
                VStack(alignment: .leading, spacing: 2) {
                    Text(position ?? "放不下")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.seal)
                    Text("\(result.glyphs.count) 種字形")
                        .font(.caption)
                        .foregroundStyle(palette.ink3)
                }
            }
            .padding(.horizontal, 14)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(position ?? "第 \(result.index + 1) 字，放不下")：\(result.character)，\(result.glyphs.count) 種字形")

            if result.glyphs.isEmpty {
                Text(isFiltered ? "沒有符合書體篩選的字形" : "字典還沒有收錄這個字")
                    .font(.subheadline)
                    .foregroundStyle(palette.ink3)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: tileWidth < GlyphTile.maxWidth ? 8 : 12) {
                        ForEach(result.glyphs) { glyph in
                            GlyphTile(glyph: glyph, isSelected: glyph.id == selectedID, width: tileWidth) { onSelect(glyph) }
                        }
                    }
                }
                .contentMargins(.horizontal, 14, for: .scrollContent)
                .scrollIndicators(.hidden)
                .frame(height: tileWidth + 32)
                // 手機上縮小，讓一開始就完整看到 3 個字形，並露出下一個的邊緣
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                    tileWidth = max(60, min(GlyphTile.maxWidth, (width - 14 - 16) / 3 - 8))
                }
            }
        }
        .padding(.vertical, 14)
    }
}

private struct GlyphTile: View {
    static let maxWidth: CGFloat = 116

    @Environment(\.palette) private var palette
    let glyph: Glyph
    let isSelected: Bool
    let width: CGFloat
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                sample
                Text(glyph.fontName)
                    .font(.brushFixed(size: 14))
                    .foregroundStyle(isSelected ? palette.seal : palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .padding(6)
            .frame(width: width, height: width + 30)
            .background(palette.surface, in: shape)
            .overlay {
                shape.strokeBorder(isSelected ? palette.seal : palette.hairline, lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .animation(.snappy, value: isSelected)
        .accessibilityLabel("\(glyph.character) \(glyph.fontName)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.md, style: .continuous) }

    /// 米字格宣紙上的字樣。
    private var sample: some View {
        GlyphImage(glyph: glyph, size: (width - 12) * 0.83)
            .frame(width: width - 12, height: width - 12)
            .background { DiagonalLines().stroke(palette.seal.opacity(0.12)) }
            .background { GuideLines(style: .cross).stroke(palette.seal.opacity(0.16)) }
            .background(Pigment.slip)
            .clipShape(.rect(cornerRadius: 11, style: .continuous))
            .brightness(palette.isDark ? -0.06 : 0)
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(palette.onSeal)
                        .frame(width: 22, height: 22)
                        .background(palette.seal, in: .circle)
                        .padding(6)
                        .transition(.scale.combined(with: .opacity))
                }
            }
    }
}
