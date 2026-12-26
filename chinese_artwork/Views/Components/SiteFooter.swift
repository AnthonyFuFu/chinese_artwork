//
//  SiteFooter.swift
//  chinese_artwork
//
//  公開頁面底部的品牌與快速連結。
//

import SwiftUI

struct SiteFooter: View {
    @Environment(\.palette) private var palette
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 12) {
                BrandMark(size: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text("墨山河")
                        .font(.brush(size: 18, relativeTo: .headline))
                        .foregroundStyle(palette.ink)
                    Text("筆墨之間，自有山河")
                        .font(.footnote)
                        .foregroundStyle(palette.ink3)
                }
            }

            HStack(alignment: .top, spacing: 16) {
                column("探索藝術") {
                    link("藝術品收藏") { router.showArtworks() }
                    ForEach(content.artworkCategories, id: \.self) { category in
                        link(category.label) { router.showArtworks(category) }
                    }
                }
                column("關於藝術家") {
                    link("藝術家名錄") { router.showArtists() }
                    ForEach(ArtistPeriod.allCases, id: \.self) { period in
                        link("\(period.label)藝術家") { router.showArtists(period) }
                    }
                    link("藝術詞典") { router.showDictionary() }
                    link("詩詞選字") { router.showDictionary(.poetry) }
                    link("春聯選字") { router.showDictionary(.couplets) }
                    link("月份雅稱") { router.showDictionary(.aliases) }
                }
            }

            column("關於我們") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16, alignment: .leading), count: 2), spacing: 0) {
                    ForEach(SitePage.all) { page in
                        NavigationLink(value: Route.sitePage(page)) { linkLabel(page.title) }
                            .buttonStyle(.plain)
                    }
                    NavigationLink(value: Route.feedback) { linkLabel("意見回報") }
                        .buttonStyle(.plain)
                }
            }

            Divider().overlay(palette.hairline)

            Text("© 墨山河")
                .font(.caption)
                .foregroundStyle(palette.ink3)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.surface.opacity(0.5), in: .rect(cornerRadius: Radius.lg, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(palette.hairline)
        }
        .padding(.top, 48)
        .padding(.bottom, 40)
        .onAppear { content.artworks.load() }
    }

    private func column(_ title: String, @ViewBuilder links: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink)
                .padding(.bottom, 4)
            links()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { linkLabel(title) }
            .buttonStyle(.plain)
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(palette.ink2)
            .frame(minHeight: 36)
            .contentShape(.rect)
    }
}
