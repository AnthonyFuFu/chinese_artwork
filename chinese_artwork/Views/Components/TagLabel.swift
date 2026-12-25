//
//  TagLabel.swift
//  chinese_artwork
//
//  小標籤：文章類型與作品類別。
//

import SwiftUI

extension ArticleType {
    /// 標籤文字色；黑金色調只以文字區分類型，不另外加色。
    func color(isDark: Bool) -> Color {
        if isDark { return Color(hex: 0xe0c892) }
        return switch self {
        case .event: Color(hex: 0xc56a00)
        case .news: Color(hex: 0x0a66d6)
        case .exhibition: Color(hex: 0x8e3fc0)
        case .update: Color(hex: 0x23863d)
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
