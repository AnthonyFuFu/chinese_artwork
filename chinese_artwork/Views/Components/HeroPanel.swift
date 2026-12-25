//
//  HeroPanel.swift
//  chinese_artwork
//
//  頁首橫幅：水墨漸層、背景大字與標題。
//

import SwiftUI

/// 橫幅上的標籤、標題與說明；首頁輪播與各頁橫幅共用。
struct HeroText: View {
    let subtitle: String?
    let title: String
    let description: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline.weight(.medium))
                    .tracking(0.8)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 30)
                    .background(.white.opacity(0.16), in: .capsule)
                    .overlay { Capsule().strokeBorder(.white.opacity(0.28)) }
                    .padding(.bottom, 14)
            }
            Text(title)
                .font(.brush(.black, size: 35, relativeTo: .largeTitle))
                .tracking(1.4)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if let description {
                Text(description)
                    .font(.callout)
                    .lineSpacing(6)
                    .foregroundStyle(.white.opacity(0.86))
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding(.top, 12)
            }
        }
        .foregroundStyle(.white)
        .multilineTextAlignment(.leading)
    }
}

struct HeroPanel: View {
    @Environment(\.palette) private var palette
    let subtitle: String
    let title: String
    let description: String
    let glyph: String

    var body: some View {
        HeroText(subtitle: subtitle, title: title, description: description)
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 360, alignment: .bottomLeading)
            .background {
                HeroBackground()
                    .overlay(alignment: .trailing) {
                        Text(glyph)
                            .font(.brushFixed(.black, size: 240))
                            .foregroundStyle(.white.opacity(0.1))
                            .fixedSize()
                            .padding(.trailing, 8)
                            .accessibilityHidden(true)
                    }
            }
            .clipShape(.rect(cornerRadius: Radius.lg, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(palette.heroEdge) }
            .pageWidth()
    }
}
