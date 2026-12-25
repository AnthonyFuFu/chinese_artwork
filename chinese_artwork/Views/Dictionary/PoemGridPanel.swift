//
//  PoemGridPanel.swift
//  chinese_artwork
//
//  集字格：把選好的字形依直書順序（由右至左、由上至下）排進朱絲格。
//

import SwiftUI

struct PoemGridPanel: View {
    @Environment(\.palette) private var palette
    /// 各格要顯示的字形，索引即書寫順序。
    let glyphs: [Glyph?]
    @Binding var settings: GridSettings
    @Binding var isPresented: Bool

    @State private var scale: CGFloat = 1
    @State private var scaleAtGestureStart: CGFloat?

    /// 放不下的字數。
    private var overflowCount: Int { max(0, glyphs.count - settings.capacity) }

    var body: some View {
        GeometryReader { proxy in
            panel(Arrangement(size: proxy.size))
        }
        .background(palette.surface)
        .foregroundStyle(palette.ink)
    }

    /// 高度不足時換排法，格子與設定才不會互相擠壓。
    private enum Arrangement {
        case stacked, sideBySide, scrolling

        init(size: CGSize) {
            if size.height >= 420 {
                self = .stacked
            } else {
                self = size.width >= 560 ? .sideBySide : .scrolling
            }
        }
    }

    private func panel(_ arrangement: Arrangement) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("集字格")
                    .font(.brush(size: 19, relativeTo: .title3))
                    .tracking(1.1)
                    .foregroundStyle(palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("雙指縮放")
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
                Spacer()
                Button("收合集字格", systemImage: "xmark") { isPresented = false }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(palette.ink3)
                    .frame(width: Layout.tapTarget, height: Layout.tapTarget)
                    .contentShape(.rect)
            }

            if overflowCount > 0 {
                Text("還有 \(overflowCount) 個字放不下，請增加列數或行數。")
                    .font(.footnote)
                    .foregroundStyle(palette.seal)
            }

            switch arrangement {
            case .stacked:
                paper.frame(minHeight: 120)
                controls
            case .sideBySide:
                HStack(alignment: .top, spacing: 16) {
                    paper
                    ScrollView { controls }
                }
            case .scrolling:
                ScrollView {
                    VStack(spacing: 12) {
                        paper.frame(height: 220)
                        controls
                    }
                }
            }
        }
        .padding(16)
    }

    private var paper: some View {
        ScrollView([.horizontal, .vertical]) {
            PoemGrid(glyphs: glyphs, settings: settings, cellWidth: 60 * scale)
                .padding(16)
        }
        .defaultScrollAnchor(.topTrailing) // 直書從右上角開始
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(palette.surfaceSunken)
        .clipShape(.rect(cornerRadius: Radius.md, style: .continuous))
        .simultaneousGesture(zoom)
    }

    private var zoom: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = scaleAtGestureStart ?? scale
                scaleAtGestureStart = start
                scale = min(max(start * value.magnification, 0.5), 3)
            }
            .onEnded { _ in scaleAtGestureStart = nil }
    }

    private var controls: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                stepper("列數", value: $settings.columns, range: GridSettings.columnRange)
                stepper("行數", value: $settings.rows, range: GridSettings.rowRange)
                stepper("空白行", value: $settings.emptyRows, range: 0...settings.rows)
            }
            option("格線") {
                SegmentedChoice(options: GuideStyle.allCases, label: \.label, selection: $settings.guide)
            }
            option("寬高比") {
                SegmentedChoice(options: CellRatio.allCases, label: \.label, selection: $settings.ratio)
            }
        }
    }

    private func stepper(_ label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            caption(label)
            NumberStepper(label: label, value: value, range: range)
        }
    }

    private func option(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        HStack(spacing: 10) {
            caption(label).frame(width: 40, alignment: .leading)
            content()
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.medium))
            .foregroundStyle(palette.ink3)
            .fixedSize()
    }
}

/// 宣紙上的朱絲格。
struct PoemGrid: View {
    @Environment(\.palette) private var palette
    let glyphs: [Glyph?]
    let settings: GridSettings
    let cellWidth: CGFloat

    private var cellHeight: CGFloat { cellWidth * settings.ratio.rawValue }
    private var line: Color { palette.seal.opacity(0.55) }

    var body: some View {
        // 間距 -1 讓相鄰格子共用同一條框線
        HStack(alignment: .top, spacing: -1) {
            ForEach((0..<settings.columns).reversed(), id: \.self) { column in
                VStack(spacing: -1) {
                    let filled = settings.filledRows(inColumn: column)
                    ForEach(0..<filled, id: \.self) { row in
                        cell(at: column * settings.rows + row)
                    }
                    if filled < settings.rows {
                        let blankRows = CGFloat(settings.rows - filled)
                        Rectangle()
                            .strokeBorder(line)
                            .frame(width: cellWidth, height: blankRows * (cellHeight - 1) + 1)
                    }
                }
            }
        }
        .padding(12)
        .background(Pigment.sheet, in: .rect(cornerRadius: 3))
        .shadow(color: .black.opacity(0.1), radius: 12, y: 6)
    }

    private func cell(at index: Int) -> some View {
        let glyph = glyphs.indices.contains(index) ? glyphs[index] : nil
        return ZStack {
            GuideLines(style: settings.guide).stroke(palette.seal.opacity(0.16))
            if let glyph {
                GlyphImage(glyph: glyph, size: cellWidth * 0.9)
                    .id(glyph)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
            }
            Rectangle().strokeBorder(line)
        }
        .frame(width: cellWidth, height: cellHeight)
        .animation(.smooth(duration: 0.45), value: glyph)
    }
}
