//
//  ResidentArtistView.swift
//  chinese_artwork
//
//  駐站藝術家的名片，以及介紹與作品頁；從這裡開始和藝術家對話。
//

import SwiftUI

struct ResidentCard: View {
    @Environment(\.palette) private var palette
    let artist: ResidentArtist

    var body: some View {
        NavigationLink(value: Route.resident(artist.id)) {
            HStack(spacing: 16) {
                AvatarView(name: artist.name, imagePath: artist.imageUrl, size: 68)
                VStack(alignment: .leading, spacing: 3) {
                    Text(artist.name)
                        .font(.brush(size: 21, relativeTo: .title3))
                        .foregroundStyle(palette.ink)
                    if !artist.styleNames.isEmpty {
                        Text(artist.styleNames)
                            .font(.footnote)
                            .foregroundStyle(palette.ink2)
                    }
                    Text(artist.worksSummary)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(palette.seal)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(palette.ink3)
                    .accessibilityHidden(true)
            }
            .padding(20)
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

struct ResidentArtistView: View {
    @Environment(\.palette) private var palette
    @Environment(ContentStore.self) private var content
    let id: ResidentArtist.ID

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                LoadStateView(remote: content.residents)
                if let artist = content.residents.value?.first(where: { $0.id == id }) {
                    introduction(of: artist)
                    SectionHead(eyebrow: "WORKS", title: "作品")
                        .padding(.top, 40)
                    if artist.works.isEmpty {
                        Text("還沒有展示作品，可以先傳訊息認識這位藝術家。")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink2)
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16, alignment: .top)], spacing: 16) {
                        ForEach(artist.works) { WorkCard(work: $0, artistID: artist.id) }
                    }
                } else if content.residents.value != nil {
                    ChatNotice(text: "找不到這位藝術家，可能已經不再公開。")
                }
            }
            .pageWidth()
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .navigationTitle("駐站藝術家")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func introduction(of artist: ResidentArtist) -> some View {
        VStack(spacing: 12) {
            AvatarView(name: artist.name, imagePath: artist.imageUrl, size: 112)
            Text(artist.name)
                .font(.brush(.black, size: 27, relativeTo: .title))
                .tracking(1.5)
                .foregroundStyle(palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            if !artist.styleNames.isEmpty {
                Text(artist.styleNames)
                    .font(.subheadline)
                    .foregroundStyle(palette.ink2)
                    .multilineTextAlignment(.center)
            }
            if let bio = artist.bio {
                Text(bio)
                    .font(.subheadline)
                    .lineSpacing(5)
                    .foregroundStyle(palette.ink2)
                    .frame(maxWidth: 640)
            }
            NavigationLink(value: Route.chat(ChatTarget(artistID: artist.id))) { Text("聯絡藝術家") }
                .buttonStyle(SealButtonStyle())
                .padding(.top, 6)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .card()
    }
}

private struct WorkCard: View {
    @Environment(\.palette) private var palette
    let work: ResidentWork
    let artistID: ResidentArtist.ID

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LinearGradient(colors: [Color(hex: 0x3a332d), Color(hex: 0x171310)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .aspectRatio(1, contentMode: .fit)
                .overlay { photos }
                .clipped()
                .overlay(alignment: .bottomTrailing) {
                    if work.images.count > 1 {
                        TagLabel(text: "\(work.images.count) 張，左右滑動", isOnImage: true).padding(12)
                    }
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(work.details)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(palette.ink3)
                Text(work.title)
                    .font(.brush(size: 19, relativeTo: .headline))
                    .foregroundStyle(palette.ink)
                if let dimension = work.dimension {
                    Text(dimension)
                        .font(.caption)
                        .foregroundStyle(palette.ink3)
                }
                Text(work.description)
                    .font(.subheadline)
                    .lineSpacing(4)
                    .foregroundStyle(palette.ink2)
                    .padding(.vertical, 6)
                sale
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .card()
    }

    @ViewBuilder
    private var photos: some View {
        if work.images.isEmpty {
            TitleSlip(title: work.title).accessibilityHidden(true)
        } else {
            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(work.images, id: \.self) { path in
                        RemoteImage(url: APIClient.imageURL(path)) { TitleSlip(title: work.title) }
                            .containerRelativeFrame([.horizontal, .vertical])
                            .clipped()
                    }
                }
            }
            .scrollTargetBehavior(.paging)
            .scrollIndicators(.hidden)
            .accessibilityLabel("\(work.title)的圖片")
        }
    }

    @ViewBuilder
    private var sale: some View {
        if work.sale == .available, let price = work.formattedPrice {
            // 字級很大時按鈕換到下一行
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) {
                    priceLabel(price)
                    Spacer(minLength: 0)
                    buyLink
                }
                VStack(alignment: .leading, spacing: 8) {
                    priceLabel(price)
                    buyLink
                }
            }
        } else {
            Text(work.sale == .sold ? "已售出" : "只供欣賞")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink3)
        }
    }

    private func priceLabel(_ price: String) -> some View {
        Text(price)
            .font(.headline)
            .foregroundStyle(palette.ink)
            .fixedSize()
    }

    private var buyLink: some View {
        NavigationLink(value: Route.chat(ChatTarget(artistID: artistID, workID: work.id))) { Text("我想購買") }
            .buttonStyle(SealButtonStyle())
            .fixedSize()
            .accessibilityLabel("我想購買\(work.title)")
    }
}
