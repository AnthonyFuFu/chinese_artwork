//
//  ArticleCard.swift
//  chinese_artwork
//
//  文章卡片：圖片、類型、日期、標題與摘要，整張可點。
//

import SwiftUI

struct ArticleCard: View {
    @Environment(\.palette) private var palette
    let article: Article
    let collection: ArticleCollection

    var body: some View {
        NavigationLink(value: Route.article(article, collection)) {
            VStack(alignment: .leading, spacing: 0) {
                if let imageName = article.imageName {
                    Color.clear
                        .aspectRatio(16 / 10, contentMode: .fit)
                        .overlay {
                            Image(imageName)
                                .resizable()
                                .scaledToFill()
                                .accessibilityHidden(true)
                        }
                        .clipped()
                        .overlay(alignment: .topLeading) { tag.padding(12) }
                } else {
                    tag.padding([.top, .horizontal], 12)
                }

                VStack(alignment: .leading, spacing: 0) {
                    Text(article.formattedDate)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(palette.ink3)
                    Text(article.title)
                        .font(.brush(size: 18, relativeTo: .headline))
                        .foregroundStyle(palette.ink)
                        .padding(.top, 6)
                        .padding(.bottom, 8)
                    Text(article.summary)
                        .font(.subheadline)
                        .lineSpacing(5)
                        .foregroundStyle(palette.ink2)
                        .lineLimit(3)
                    Spacer(minLength: 16)
                    ArrowLabel(text: article.linkText)
                }
                .multilineTextAlignment(.leading)
                .padding(20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .card()
        }
        .buttonStyle(.plain)
    }

    private var tag: some View {
        TagLabel(text: article.type.label, color: article.type.color(isDark: palette.isDark), isOnImage: true)
    }
}
