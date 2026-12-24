//
//  Surfaces.swift
//  chinese_artwork
//
//  卡片、玻璃面板與按鈕樣式。
//  依 Apple HIG：玻璃只用在浮在內容之上的導覽與控制層，內容用實色卡片。
//

import SwiftUI

private struct CardModifier: ViewModifier {
    @Environment(\.palette) private var palette
    let radius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(palette.surface)
            .clipShape(shape)
            .overlay { shape.strokeBorder(palette.hairline) }
            .background {
                shape.fill(palette.surface)
                    .shadow(color: palette.shadow.opacity(palette.isDark ? 0.25 : 0.06), radius: 6, y: 4)
            }
    }
}

extension View {
    /// 實色內容卡。
    func card(radius: CGFloat = Radius.lg) -> some View {
        modifier(CardModifier(radius: radius))
    }

    /// Liquid Glass 面板；visionOS 沒有 glassEffect，改用系統材質。
    @ViewBuilder
    func glassPanel(in shape: some Shape) -> some View {
        #if os(visionOS)
        background(.regularMaterial, in: shape)
        #else
        glassEffect(.regular, in: shape)
        #endif
    }

    /// 捲動時收起鍵盤；visionOS 的鍵盤是獨立視窗，沒有這個行為。
    @ViewBuilder
    func dismissesKeyboardOnScroll() -> some View {
        #if os(visionOS)
        self
        #else
        scrollDismissesKeyboard(.immediately)
        #endif
    }

    /// 頁面內容的左右留白與最大寬度。
    func pageWidth() -> some View {
        padding(.horizontal, Layout.gutter)
            .frame(maxWidth: Layout.maxWidth)
            .frame(maxWidth: .infinity)
    }
}

/// 實心的主要按鈕。
struct SealButtonStyle: ButtonStyle {
    @Environment(\.palette) private var palette
    var height: CGFloat = Layout.tapTarget
    var padding: CGFloat = 20

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(palette.onSeal)
            .lineLimit(1)
            .padding(.horizontal, padding)
            .frame(minHeight: height)
            .background(configuration.isPressed ? palette.sealStrong : palette.seal, in: .capsule)
            .contentShape(.capsule)
    }
}
