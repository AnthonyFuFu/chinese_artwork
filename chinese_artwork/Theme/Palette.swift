//
//  Palette.swift
//  chinese_artwork
//
//  設計 token：對應 Angular 專案的 styles/tokens.css。
//  畫面只使用 token，不寫死色碼；新增或調整色調只需改這裡。
//

import SwiftUI

/// 一個色調的所有顏色。
nonisolated struct Palette: Sendable {
    // 紙與墨
    var paper = Color(hex: 0xf4f1eb)
    var paperDeep = Color(hex: 0xebe6dc)
    var ink = Color(hex: 0x1d1d1f)
    var ink2 = Color(hex: 0x4a4a4f)
    var ink3 = Color(hex: 0x86868b)

    // 品牌強調色（朱砂印）
    var seal = Color(hex: 0xb4412e)
    var sealStrong = Color(hex: 0x9a3424)
    var onSeal = Color.white
    var danger = Color(hex: 0xc0312b)

    // 背景光暈與橫幅
    var glow2 = Color(hex: 0xb8893b)
    var glow3 = Color(hex: 0x3f7f6e)
    var heroFrom = Color(hex: 0x2b2622)
    var heroTo = Color(hex: 0x14110f)
    var heroGlow1 = Color(hex: 0xb8893b)
    var heroGlow2 = Color(hex: 0xb4412e)
    var heroEdge = Color.clear
    var heroButton = Color.white

    // 內容卡片
    var surface = Color.white
    var surfaceMuted = Color(hex: 0xf8f6f2)
    var surfaceSunken = Color.black.opacity(0.04)
    var hairline = Color.black.opacity(0.08)
    var hairlineStrong = Color.black.opacity(0.14)
    var shadow = Color(hex: 0x1c140a)

    var isDark = false

    /// 印章的漸層底色。
    var sealGradient: LinearGradient {
        LinearGradient(colors: [seal, sealStrong], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// 固定不隨色調改變的顏色（紙本與墨色永遠是紙本與墨色）。
nonisolated enum Pigment {
    static let ink = Color(hex: 0x1d1d1f)
    static let slip = Color(hex: 0xf7f3ea)
    static let sheet = Color(hex: 0xfbf8f1)
    /// 春聯紅紙與灑金。
    static let festive = Color(hex: 0xc9252b)
    static let goldLeaf = Color(hex: 0xf6cf6b)
}

nonisolated enum Radius {
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 22
    static let xl: CGFloat = 30
}

nonisolated enum Layout {
    static let gutter: CGFloat = 16
    static let maxWidth: CGFloat = 1280
    /// Apple HIG 最小觸控尺寸。
    static let tapTarget: CGFloat = 44
}

nonisolated extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}

extension EnvironmentValues {
    /// 目前色調的顏色；在子畫面覆寫即可局部換色（例如帳號設定的色調預覽）。
    @Entry var palette = Palette()
}
