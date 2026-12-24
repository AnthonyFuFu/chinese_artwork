//
//  HomeView.swift
//  chinese_artwork
//
//  首頁：輪播、最新消息與精選專題。
//

import SwiftUI

struct HomeView: View {
    @Environment(ContentStore.self) private var content

    private var articles: [Article] { content.articles.value ?? [] }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BannerCarousel(banners: content.banners.value ?? [])
                    .padding(.top, 8)
                    .onAppear { content.banners.load() }

                SectionHead(eyebrow: "NEWS", title: "最新消息")
                    .pageWidth()
                    .padding(.top, 48)
                LoadStateView(remote: content.articles)
                newsCarousel

                VStack(alignment: .leading, spacing: 0) {
                    SectionHead(eyebrow: "FEATURED", title: "精選專題")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                        ForEach(articles) { ArticleCard(article: $0, collection: .featured) }
                    }

                    SiteFooter()
                }
                .pageWidth()
                .padding(.top, 48)
            }
        }
    }

    private var newsCarousel: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 16) {
                ForEach(articles) { article in
                    ArticleCard(article: article, collection: .news)
                        .frame(width: 300)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .scrollTargetLayout()
            .padding(.vertical, 12) // 留給卡片陰影
        }
        .contentMargins(.horizontal, Layout.gutter, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .frame(maxWidth: Layout.maxWidth)
        .frame(maxWidth: .infinity)
        .padding(.vertical, -12)
    }
}
