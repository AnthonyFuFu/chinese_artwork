//
//  TagLabel.swift
//  chinese_artwork
//
//  小標籤：文章類型與作品類別。
//

import SwiftUI

extension ArticleType {
    /// 標籤文字色（淺色、暗色調）。
    func color(isDark: Bool) -> Color {
        switch self {
        case .event: Color(hex: isDark ? 0xffb34d : 0xc56a00)
        case .news: Color(hex: isDark ? 0x5eaaff : 0x0a66d6)
        case .exhibition: Color(hex: isDark ? 0xd49af5 : 0x8e3fc0)
        case .update: Color(hex: isDark ? 0x5fd97f : 0x23863d)
        }
    }
}

struct TagLabel: View {
    @Environment(\.palette) private var palette
    let text: String
    /// nil 時用一般文字色。
    var color: Color?
    /// 疊在圖片上時加一層底色，確保看得清楚。
    var isOnImage = false

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .tracking(0.5)
            .foregroundStyle(color ?? palette.ink)
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .background((color ?? palette.ink).opacity(isOnImage ? 0.08 : 0.13), in: .capsule)
            .background(isOnImage ? palette.surface.opacity(0.86) : .clear, in: .capsule)
    }
}
