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
        case .dark: "黑金色調"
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
        case .dark: "墨金"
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
            // 墨黑底、象牙白文字，金色只用在線條、強調與光暈
            p.paper = Color(hex: 0x141315)
            p.paperDeep = Color(hex: 0x0d0c0e)
            p.ink = Color(hex: 0xf3ecdd)
            p.ink2 = Color(hex: 0xcfc6b4)
            p.ink3 = Color(hex: 0x9b9281)
            p.seal = Color(hex: 0xc8ae78)
            p.sealStrong = Color(hex: 0xe0c892)
            p.onSeal = Color(hex: 0x1a1508)
            p.danger = Color(hex: 0xf0907f)
            p.glow2 = Color(hex: 0xa68a52)
            p.glow3 = Color(hex: 0x7a6334)
            p.heroFrom = Color(hex: 0x2a231a)
            p.heroTo = Color(hex: 0x0d0c0e)
            p.heroGlow1 = Color(hex: 0xa88a52)
            p.heroGlow2 = Color(hex: 0x68522c)
            p.heroEdge = p.seal.opacity(0.4)
            p.heroButton = p.seal
            p.surface = Color(hex: 0x1d1b1e)
            p.surfaceMuted = Color(hex: 0x252226)
            p.surfaceSunken = p.ink.opacity(0.06)
            p.hairline = p.seal.opacity(0.18)
            p.hairlineStrong = p.seal.opacity(0.36)
            p.shadow = .black
            p.isDark = true
        }
        return p
    }
}
