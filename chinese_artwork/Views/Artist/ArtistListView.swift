//
//  ArtistListView.swift
//  chinese_artwork
//
//  可以聯絡的駐站藝術家，以及可依時期篩選的歷代名家。
//

import SwiftUI

struct ArtistListView: View {
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content

    private var artists: [Artist] {
        (content.artists.value ?? []).filter { router.artistPeriod == nil || $0.period == router.artistPeriod }
    }

    var body: some View {
        @Bindable var router = router

        ScrollView {
            VStack(alignment: .leading, spacing: 48) {
                HeroPanel(
                    subtitle: "藝術家名錄",
                    title: "執筆的人",
                    description: "從東晉的書聖到當代的水墨實驗，認識一筆一畫背後的創作者。",
                    glyph: "人"
                )
                VStack(alignment: .leading, spacing: 0) {
                    if let residents = content.residents.value, !residents.isEmpty {
                        SectionHead(eyebrow: "RESIDENT ARTISTS", title: "駐站藝術家", description: "可以直接傳訊息，詢問或購買他們的作品。")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                            ForEach(residents) { ResidentCard(artist: $0) }
                        }
                        .padding(.bottom, 48)
                    }
                    SectionHead(eyebrow: "ARTISTS", title: "歷代名家") {
                        FilterTabs(options: ArtistPeriod.allCases, label: \.label, selection: $router.artistPeriod)
                    }
                    LoadStateView(remote: content.artists)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                        ForEach(artists) { ArtistCard(artist: $0) }
                    }
                    SiteFooter()
                }
                .pageWidth()
            }
            .padding(.top, 8)
        }
        .onAppear { content.residents.load() }
    }
}

struct ArtistCard: View {
    @Environment(\.palette) private var palette
    let artist: Artist

    var body: some View {
        HStack(spacing: 0) {
            // 沒有肖像時以姓氏大字呈現
            Color.clear
                .overlay {
                    RemoteImage(url: artist.imageURL) {
                        Text(artist.name.prefix(1))
                            .font(.brushFixed(.black, size: 64))
                            .foregroundStyle(Pigment.slip)
                    }
                }
                .frame(width: 112)
                .frame(maxHeight: .infinity)
                .background(portrait)
                .clipped()
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 0) {
                Text(artist.era ?? "")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(palette.ink3)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(artist.name)
                        .font(.brush(size: 21, relativeTo: .title3))
                        .tracking(1.3)
                        .foregroundStyle(palette.ink)
                    Text(artist.field ?? "")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.seal)
                }
                .padding(.top, 4)
                Text(artist.bio ?? "")
                    .font(.subheadline)
                    .lineSpacing(5)
                    .foregroundStyle(palette.ink2)
                    .padding(.top, 8)
                Spacer(minLength: 12)
                if !artist.works.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text("代表作")
                            .font(.caption)
                            .foregroundStyle(palette.ink3)
                            .fixedSize()
                        Text(artist.works.map { "《\($0)》" }.joined())
                            .font(.brush(size: 14, relativeTo: .subheadline))
                            .foregroundStyle(palette.ink)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .fixedSize(horizontal: false, vertical: true)
        .card()
        .accessibilityElement(children: .combine)
    }

    private var portrait: LinearGradient {
        let colors = switch artist.period {
        case .ancient: [palette.heroFrom, palette.heroTo]
        case .modern: [palette.heroGlow2, palette.heroGlow2.mix(with: .black, by: 0.32)]
        case .contemporary: [Color(hex: 0x3f7f6e), Color(hex: 0x23493f)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottomTrailing)
    }
}
