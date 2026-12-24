//
//  HomeView.swift
//  chinese_artwork
//
//  首頁：輪播、最新消息、精選專題與會員列表。
//

import SwiftUI

struct HomeView: View {
    @Environment(\.palette) private var palette

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                BannerCarousel(banners: Banner.samples)
                    .padding(.top, 8)

                SectionHead(eyebrow: "NEWS", title: "最新消息")
                    .pageWidth()
                    .padding(.top, 48)
                newsCarousel

                VStack(alignment: .leading, spacing: 0) {
                    SectionHead(eyebrow: "FEATURED", title: "精選專題")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                        ForEach(Article.samples) { ArticleCard(article: $0, collection: .featured) }
                    }

                    SectionHead(eyebrow: "MEMBERS", title: "會員列表")
                        .padding(.top, 48)
                    // 網站的會員 API 尚未啟用，與網站一樣先顯示空狀態
                    Text("沒有會員資料")
                        .font(.subheadline)
                        .foregroundStyle(palette.ink3)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .card()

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
                ForEach(Article.samples) { article in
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
