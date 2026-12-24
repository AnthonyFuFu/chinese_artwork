//
//  ArticleView.swift
//  chinese_artwork
//
//  文章詳細頁。
//

import SwiftUI

struct ArticleView: View {
    @Environment(\.palette) private var palette
    @Environment(ContentStore.self) private var content
    let article: Article
    let collection: ArticleCollection

    private var others: [Article] {
        Array((content.articles.value ?? []).filter { $0.id != article.id }.prefix(3))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 12) {
                        TagLabel(text: article.type.label, color: article.type.color(isDark: palette.isDark))
                        Text(article.formattedDate)
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                    }
                    Text(article.title)
                        .font(.brush(.black, size: 30, relativeTo: .largeTitle))
                        .tracking(0.9)
                        .lineSpacing(4)
                        .foregroundStyle(palette.ink)
                        .padding(.top, 16)
                        .accessibilityAddTraits(.isHeader)
                    Text(article.summary)
                        .font(.body)
                        .lineSpacing(9)
                        .foregroundStyle(palette.ink2)
                        .padding(.top, 18)

                    if let imageURL = article.imageURL {
                        Color.clear
                            .aspectRatio(4 / 3, contentMode: .fit)
                            .overlay { RemoteImage(url: imageURL) { palette.surfaceSunken } }
                            .clipShape(.rect(cornerRadius: Radius.lg, style: .continuous))
                            .padding(.top, 28)
                            .accessibilityHidden(true)
                    }

                    Divider().overlay(palette.hairline).padding(.vertical, 32)

                    VStack(alignment: .leading, spacing: 26) {
                        ForEach(article.body, id: \.self) { paragraph in
                            Text(paragraph)
                                .font(.brush(.medium, size: 18))
                                .lineSpacing(14)
                                .foregroundStyle(palette.ink)
                        }
                    }
                    .textSelection(.enabled)
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)

                SectionHead(eyebrow: "MORE", title: "其他\(collection.label)")
                    .padding(.top, 56)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                    ForEach(others) { ArticleCard(article: $0, collection: collection) }
                }
            }
            .pageWidth()
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .navigationTitle(collection.label)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
