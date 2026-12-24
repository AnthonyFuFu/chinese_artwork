//
//  Tone.swift
//  chinese_artwork
//
//  七種色調，與 Angular 專案的 theme.service.ts 相同。
//

import SwiftUI

nonisolated enum Tone: String, CaseIterable, Identifiable, Sendable {
    case light, white, blue, purple, pink, mineral, dark

    var id: String { rawValue }

    var name: String {
        switch self {
        case .light: "橘色調"
        case .white: "白色調"
        case .blue: "藍色調"
        case .purple: "紫色調"
        case .pink: "粉色調"
        case .mineral: "石青石綠"
        case .dark: "暗色調"
        }
    }

    var pigment: String {
        switch self {
        case .light: "朱砂"
        case .white: "素白"
        case .blue: "靛青"
        case .purple: "藤紫"
        case .pink: "桃粉"
        case .mineral: "青綠山水"
        case .dark: "夜墨"
        }
    }

    var palette: Palette {
        var p = Palette()
        switch self {
        case .light:
            break
        case .white:
            p.paper = Color(hex: 0xf6f6f7)
            p.paperDeep = Color(hex: 0xececee)
            p.surfaceMuted = Color(hex: 0xf7f7f8)
            p.seal = Color(hex: 0x3d3d42)
            p.sealStrong = Color(hex: 0x1f1f23)
            p.glow2 = Color(hex: 0x9698a0)
            p.glow3 = Color(hex: 0xaaacb4)
            p.heroFrom = Color(hex: 0x36363b)
            p.heroTo = Color(hex: 0x17171a)
            p.heroGlow1 = Color(hex: 0x9698a2)
            p.heroGlow2 = Color(hex: 0x60626c)
            p.shadow = Color(hex: 0x141418)
        case .blue:
            p.paper = Color(hex: 0xedf2f8)
            p.paperDeep = Color(hex: 0xdfe8f2)
            p.surfaceMuted = Color(hex: 0xf3f7fb)
            p.seal = Color(hex: 0x2b5f9e)
            p.sealStrong = Color(hex: 0x204a7e)
            p.glow2 = Color(hex: 0x569ccc)
            p.glow3 = Color(hex: 0x606cbe)
            p.heroFrom = Color(hex: 0x1d2a3c)
            p.heroTo = Color(hex: 0x0d131c)
            p.heroGlow1 = Color(hex: 0x5496c8)
            p.heroGlow2 = Color(hex: 0x2b5faa)
            p.shadow = Color(hex: 0x0c1a30)
        case .purple:
            p.paper = Color(hex: 0xf3f0f9)
            p.paperDeep = Color(hex: 0xe8e2f3)
            p.surfaceMuted = Color(hex: 0xf8f6fc)
            p.seal = Color(hex: 0x6f4fa8)
            p.sealStrong = Color(hex: 0x573b89)
            p.glow2 = Color(hex: 0xba78be)
            p.glow3 = Color(hex: 0x6070c4)
            p.heroFrom = Color(hex: 0x2a2338)
            p.heroTo = Color(hex: 0x130f1b)
            p.heroGlow1 = Color(hex: 0xb274ba)
            p.heroGlow2 = Color(hex: 0x6848ac)
            p.shadow = Color(hex: 0x1c1030)
        case .pink:
            p.paper = Color(hex: 0xfbf0f3)
            p.paperDeep = Color(hex: 0xf5e2e8)
            p.surfaceMuted = Color(hex: 0xfdf6f8)
            p.seal = Color(hex: 0xb83b66)
            p.sealStrong = Color(hex: 0x982c52)
            p.glow2 = Color(hex: 0xe89c80)
            p.glow3 = Color(hex: 0xb080c8)
            p.heroFrom = Color(hex: 0x38232b)
            p.heroTo = Color(hex: 0x1a0f14)
            p.heroGlow1 = Color(hex: 0xe29284)
            p.heroGlow2 = Color(hex: 0xb83b66)
            p.shadow = Color(hex: 0x300e1a)
        case .mineral:
            // 主色石綠，漸層與光暈帶入石青
            p.paper = Color(hex: 0xebf3f0)
            p.paperDeep = Color(hex: 0xdbe9e4)
            p.surfaceMuted = Color(hex: 0xf3f8f6)
            p.seal = Color(hex: 0x1f7a68)
            p.sealStrong = Color(hex: 0x1d5c86)
            p.glow2 = Color(hex: 0x2a6f9e)
            p.glow3 = Color(hex: 0xb8964a)
            p.heroFrom = Color(hex: 0x17302f)
            p.heroTo = Color(hex: 0x0b1719)
            p.heroGlow1 = Color(hex: 0x266ca0)
            p.heroGlow2 = Color(hex: 0x1f8068)
            p.shadow = Color(hex: 0x082422)
        case .dark:
            p.paper = Color(hex: 0x111113)
            p.paperDeep = Color(hex: 0x0a0a0b)
            p.ink = Color(hex: 0xf5f5f7)
            p.ink2 = Color(hex: 0xc7c7cc)
            p.ink3 = Color(hex: 0x8e8e93)
            p.seal = Color(hex: 0xec7a64)
            p.sealStrong = Color(hex: 0xff8c75)
            p.onSeal = Color(hex: 0x1a0b07)
            p.danger = Color(hex: 0xff8a80)
            p.glow2 = Color(hex: 0xd9b26b)
            p.glow3 = Color(hex: 0x6fbfa8)
            p.surface = Color(hex: 0x1c1c1e)
            p.surfaceMuted = Color(hex: 0x232326)
            p.surfaceSunken = Color.white.opacity(0.06)
            p.hairline = Color.white.opacity(0.08)
            p.hairlineStrong = Color.white.opacity(0.16)
            p.shadow = .black
            p.isDark = true
        }
        return p
    }
}
