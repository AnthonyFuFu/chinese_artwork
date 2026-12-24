//
//  ArtworkListView.swift
//  chinese_artwork
//
//  藝術品收藏，可依類別篩選。
//

import SwiftUI

struct ArtworkListView: View {
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content

    private var artworks: [Artwork] {
        (content.artworks.value ?? []).filter { router.artworkCategory == nil || $0.category == router.artworkCategory }
    }

    var body: some View {
        @Bindable var router = router

        ScrollView {
            VStack(alignment: .leading, spacing: 48) {
                HeroPanel(
                    subtitle: "藝術品收藏",
                    title: "傳世之作",
                    description: "山水、法帖、窯火與刀痕，走近那些跨越千年仍在說話的作品。",
                    glyph: "藝"
                )
                VStack(alignment: .leading, spacing: 0) {
                    SectionHead(eyebrow: "COLLECTION", title: "作品") {
                        FilterTabs(options: content.artworkCategories, label: \.label, selection: $router.artworkCategory)
                    }
                    LoadStateView(remote: content.artworks)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                        ForEach(artworks) { ArtworkCard(artwork: $0) }
                    }
                    SiteFooter()
                }
                .pageWidth()
            }
            .padding(.top, 8)
        }
    }
}

struct ArtworkCard: View {
    @Environment(\.palette) private var palette
    let artwork: Artwork

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LinearGradient(colors: coverColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    RemoteImage(url: artwork.imageURL) { TitleSlip(title: artwork.title) }
                        .accessibilityHidden(true)
                }
                .clipped()
                .overlay(alignment: .topLeading) {
                    TagLabel(text: artwork.category.label, isOnImage: true).padding(12)
                }

            VStack(alignment: .leading, spacing: 0) {
                Text(artwork.era ?? "")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(palette.ink3)
                Text(artwork.title)
                    .font(.brush(size: 19, relativeTo: .headline))
                    .foregroundStyle(palette.ink)
                    .padding(.top, 4)
                Text(artwork.creator)
                    .font(.subheadline)
                    .foregroundStyle(palette.ink2)
                    .padding(.top, 2)
                Text(artwork.details)
                    .font(.subheadline)
                    .lineSpacing(4)
                    .foregroundStyle(palette.ink3)
                    .padding(.top, 10)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card()
        .accessibilityElement(children: .combine)
    }

    private var coverColors: [Color] {
        switch artwork.categoryCode {
        case "calligraphy": [Color(hex: 0x3a332d), Color(hex: 0x171310)] // 墨
        case "seal": [Color(hex: 0xa5402f), Color(hex: 0x6b2219)] // 朱砂
        case "ceramics": [Color(hex: 0x9dbbb0), Color(hex: 0x5f877a)] // 青瓷
        case "sculpture": [Color(hex: 0xb98f4d), Color(hex: 0x7a5826)] // 木
        default: [Color(hex: 0x4a5560), Color(hex: 0x232a31)] // 繪畫：黛
        }
    }
}

/// 直書的題簽，像線裝書封面。
private struct TitleSlip: View {
    let title: String

    var body: some View {
        VStack(spacing: 3) {
            ForEach(Array(title.enumerated()), id: \.offset) { _, character in
                Text(String(character)).font(.brushFixed(size: 22))
            }
        }
        .foregroundStyle(Pigment.ink)
        .padding(.horizontal, 13)
        .padding(.vertical, 18)
        .background(Pigment.slip)
        .overlay { Rectangle().strokeBorder(Pigment.ink.opacity(0.35)).padding(4) }
        .shadow(color: .black.opacity(0.25), radius: 9, y: 6)
    }
}
