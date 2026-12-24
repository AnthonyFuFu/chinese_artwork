//
//  Backgrounds.swift
//  chinese_artwork
//
//  宣紙底色與水墨橫幅的漸層背景。
//

import SwiftUI

/// 橢圓光暈：中心最濃，到邊緣淡出。
private struct Glow: View {
    let color: Color
    let radius: CGSize

    var body: some View {
        Circle()
            .fill(RadialGradient(
                colors: [color, color.opacity(0)],
                center: .center, startRadius: 0, endRadius: radius.width
            ))
            .frame(width: radius.width * 2, height: radius.width * 2)
            .scaleEffect(x: 1, y: radius.width > 0 ? radius.height / radius.width : 1)
    }
}

/// 整頁背景：宣紙加三處光暈。
struct PaperBackground: View {
    @Environment(\.palette) private var palette

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                palette.paper
                Glow(color: palette.seal.opacity(palette.isDark ? 0.14 : 0.16), radius: CGSize(width: 470, height: 358))
                    .position(x: size.width * 0.08, y: size.height * -0.06)
                Glow(color: palette.glow2.opacity(palette.isDark ? 0.08 : 0.14), radius: CGSize(width: 403, height: 336))
                    .position(x: size.width, y: size.height * 0.12)
                Glow(color: palette.glow3.opacity(palette.isDark ? 0.08 : 0.12), radius: CGSize(width: 538, height: 403))
                    .position(x: size.width * 0.7, y: size.height * 1.1)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// 橫幅背景：深色漸層，右上與左下各一處光暈。
struct HeroBackground: View {
    @Environment(\.palette) private var palette

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(colors: [palette.heroFrom, palette.heroTo], startPoint: .topLeading, endPoint: .bottomTrailing)
                Glow(color: palette.heroGlow2.opacity(0.6), radius: CGSize(width: size.width * 0.49, height: size.height * 0.63))
                    .position(x: size.width * 0.1, y: size.height * 0.9)
                Glow(color: palette.heroGlow1.opacity(0.55), radius: CGSize(width: size.width * 0.42, height: size.height * 0.56))
                    .position(x: size.width * 0.8, y: size.height * 0.2)
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}
