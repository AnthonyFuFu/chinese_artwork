//
//  PoemGridPanel.swift
//  chinese_artwork
//
//  集字格與春聯：把選好的字形依書寫順序排到紙上。
//  平時只佔畫面底部一條（PoemGridBar），不擋住字形；點開才看整張。
//

import SwiftUI

struct PoemGridPanel: View {
    @Environment(\.palette) private var palette
    let layout: PaperLayout
    /// 各格要顯示的字形，索引即書寫順序。
    let glyphs: [Glyph?]
    @Binding var settings: GridSettings
    @Binding var isPresented: Bool
    let onFindCouplet: () -> Void

    @State private var showsControls = false
    @State private var zoom: CGFloat = 1
    @State private var zoomAtGestureStart: CGFloat?

    private static let zoomRange: ClosedRange<CGFloat> = 0.5...4
    /// 整張縮到放得下的倍率範圍；座標一格為 60。
    private static let fitRange: ClosedRange<CGFloat> = 0.3...1.6
    private static let deskPadding: CGFloat = 14

    /// 放不下的字數。
    private var overflowCount: Int { max(0, glyphs.count - layout.cells.count) }

    var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading, spacing: 10) {
                header
                if overflowCount > 0 {
                    Text("還有 \(overflowCount) 個字放不下\(settings.paper == .grid ? "，請增加列數或行數。" : "。")")
                        .font(.footnote)
                        .foregroundStyle(palette.seal)
                }
                // 又寬又矮（手機橫放）時，紙張與設定並排
                if proxy.size.height < 420, proxy.size.width >= 560 {
                    HStack(alignment: .top, spacing: 16) {
                        desk
                        ScrollView { controls }.frame(width: proxy.size.width * 0.42)
                    }
                } else {
                    desk.frame(minHeight: proxy.size.height * 0.4)
                    ViewThatFits(in: .vertical) {
                        controls
                        ScrollView { controls }
                    }
                    .layoutPriority(1) // 設定先取得需要的高度，放不下才捲動
                }
            }
            .padding(14)
        }
        .background(palette.surface)
        .foregroundStyle(palette.ink)
    }

    private var header: some View {
        HStack(spacing: 10) {
            SegmentedChoice(options: PaperKind.allCases, label: \.label, selection: Binding { settings.paper } set: {
                settings.paper = $0
                zoom = 1
                showsControls = true
            })
            .frame(maxWidth: 420)
            Spacer(minLength: 0)
            Button("收合", systemImage: "xmark") { isPresented = false }
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
                .foregroundStyle(palette.ink2)
                .frame(width: Layout.tapTarget, height: Layout.tapTarget)
                .contentShape(.rect)
        }
    }

    private var desk: some View {
        GeometryReader { proxy in
            ScrollView([.horizontal, .vertical]) {
                PaperView(layout: layout, glyphs: glyphs, settings: settings, scale: fitScale(in: proxy.size) * zoom)
                    .padding(Self.deskPadding)
                    .frame(minWidth: proxy.size.width, minHeight: proxy.size.height)
            }
            .defaultScrollAnchor(.topTrailing) // 直書從右上角開始
        }
        .background(palette.surfaceSunken)
        .clipShape(.rect(cornerRadius: Radius.md, style: .continuous))
        .simultaneousGesture(pinch)
    }

    private func fitScale(in size: CGSize) -> CGFloat {
        let fit = min(
            (size.width - Self.deskPadding * 2) / layout.size.width,
            (size.height - Self.deskPadding * 2) / layout.size.height
        )
        return min(max(fit, Self.fitRange.lowerBound), Self.fitRange.upperBound)
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = zoomAtGestureStart ?? zoom
                zoomAtGestureStart = start
                setZoom(start * value.magnification)
            }
            .onEnded { _ in zoomAtGestureStart = nil }
    }

    private func setZoom(_ value: CGFloat) {
        zoom = min(max(value, Self.zoomRange.lowerBound), Self.zoomRange.upperBound)
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                Button { withAnimation(.snappy) { showsControls.toggle() } } label: {
                    Label("設定", systemImage: "slider.horizontal.3")
                        .foregroundStyle(showsControls ? palette.seal : palette.ink2)
                        .padding(.horizontal, 12)
                        .frame(minHeight: Layout.tapTarget)
                        .background(showsControls ? palette.surfaceSunken : .clear, in: .capsule)
                        .contentShape(.capsule)
                }
                .accessibilityValue(showsControls ? "已展開" : "已收合")
                Spacer(minLength: 0)
                tool("縮小", symbol: "minus") { setZoom(zoom * 0.8) }
                Button("整張") { zoom = 1 }
                    .frame(minHeight: Layout.tapTarget)
                    .disabled(zoom == 1)
                    .opacity(zoom == 1 ? 0.4 : 1)
                tool("放大", symbol: "plus") { setZoom(zoom * 1.25) }
            }
            .buttonStyle(.plain)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(palette.ink2)
            .lineLimit(1)

            if showsControls {
                GridControls(settings: $settings)
                if settings.paper == .couplet {
                    Button(action: onFindCouplet) {
                        ArrowLabel(text: "找現成的春聯")
                            .frame(minHeight: Layout.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func tool(_ label: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(label, systemImage: symbol, action: action)
            .labelStyle(.iconOnly)
            .frame(width: Layout.tapTarget, height: Layout.tapTarget)
            .contentShape(.rect)
    }
}

/// 收合時的一條：看得到最近選的字與進度，點一下看整張。
struct PoemGridBar: View {
    @Environment(\.palette) private var palette
    let paper: PaperKind
    let glyphs: [Glyph?]
    let capacity: Int
    let onOpen: () -> Void

    var body: some View {
        let filled = glyphs.compactMap { $0 }
        Button(action: onOpen) {
            HStack(spacing: 10) {
                Image(systemName: paper == .grid ? "squareshape.split.3x3" : "rectangle.split.3x1")
                    .foregroundStyle(palette.seal)
                Text(paper.label)
                    .font(.brush(size: 16))
                    .foregroundStyle(palette.ink)
                    .fixedSize()
                // 最近幾個字；放不下的往左隱藏
                Color.clear
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .overlay(alignment: .trailing) {
                        HStack(spacing: 4) {
                            ForEach(Array(filled.suffix(8).enumerated()), id: \.offset) { _, glyph in
                                GlyphImage(glyph: glyph, size: 30)
                                    .padding(3)
                                    .background(Pigment.sheet, in: .rect(cornerRadius: 6))
                            }
                        }
                        .fixedSize()
                    }
                    .clipped()
                Text("\(filled.count) / \(capacity)")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(palette.ink3)
                    .fixedSize()
                Image(systemName: "chevron.up")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(palette.seal)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1) // 再大就放不下預覽的字
            .padding(.horizontal, 14)
            .frame(maxWidth: 480, minHeight: 50)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassPanel(in: .capsule)
        .accessibilityLabel("展開\(paper.label)，已選 \(filled.count) 個字")
    }
}
