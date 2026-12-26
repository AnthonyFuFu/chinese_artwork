//
//  SectionHead.swift
//  chinese_artwork
//
//  區塊標題：小字英文、書法字標題，右側可放篩選。
//  寬度不足時篩選會換到下一行。
//

import SwiftUI

struct SectionHead<Trailing: View>: View {
    @Environment(\.palette) private var palette
    let eyebrow: String
    let title: String
    /// 標題下方的說明。
    var description: String?
    @ViewBuilder var trailing: Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .bottom, spacing: 16) {
                    heading
                    Spacer(minLength: 0)
                    trailing
                }
                VStack(alignment: .leading, spacing: 14) {
                    heading
                    ScrollView(.horizontal) { trailing }
                        .scrollIndicators(.hidden)
                }
            }
            if let description {
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(palette.ink2)
            }
        }
        .padding(.bottom, 20)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 1.5)
                    .frame(width: 5, height: 5)
                    .rotationEffect(.degrees(45))
                Text(eyebrow)
                    .font(.caption.weight(.semibold))
                    .tracking(1.4)
            }
            .foregroundStyle(palette.seal)
            .accessibilityHidden(true)

            Text(title)
                .font(.brush(size: 22, relativeTo: .title2))
                .foregroundStyle(palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .fixedSize()
    }
}

extension SectionHead where Trailing == EmptyView {
    init(eyebrow: String, title: String, description: String? = nil) {
        self.init(eyebrow: eyebrow, title: title, description: description) { EmptyView() }
    }
}

/// 工作區頁面（字典、部首、帳號）的大標題。
struct PageTitle: View {
    @Environment(\.palette) private var palette
    let title: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.brush(.black, size: 27, relativeTo: .title))
                .tracking(1.5)
                .foregroundStyle(palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(description)
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
        }
        .padding(.top, 8)
    }
}

/// 帶箭頭的文字連結。
struct ArrowLabel: View {
    @Environment(\.palette) private var palette
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
            Image(systemName: "arrow.right").imageScale(.small)
        }
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(palette.seal)
    }
}
