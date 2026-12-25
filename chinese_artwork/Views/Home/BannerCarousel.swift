//
//  BannerCarousel.swift
//  chinese_artwork
//
//  首頁輪播：每 7 秒自動換頁；開啟「減少動態效果」時停止自動播放。
//

import SwiftUI

struct BannerCarousel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.palette) private var palette
    @Environment(\.dynamicTypeSize) private var typeSize
    let banners: [Banner]

    @State private var currentID: Banner.ID?

    private var currentIndex: Int {
        banners.firstIndex { $0.id == currentID } ?? 0
    }

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(banners) { banner in
                    BannerSlide(banner: banner)
                        .containerRelativeFrame(.horizontal)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $currentID)
        .scrollIndicators(.hidden)
        // 矮螢幕（小手機、橫放）縮短橫幅，下方的消息才看得到
        // 系統字級很大時加高，文字才不會被切掉
        .containerRelativeFrame(.vertical) { [isLarge = typeSize.isAccessibilitySize] height, _ in
            min(max(height * 0.75, 340), 520) * (isLarge ? 1.6 : 1)
        }
        .background { HeroBackground() }
        .overlay(alignment: .bottom) { dots }
        .clipShape(.rect(cornerRadius: Radius.lg, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: Radius.lg, style: .continuous).strokeBorder(palette.heroEdge).allowsHitTesting(false) }
        .pageWidth()
        // 換頁（含手動滑動）後重新計時
        .task(id: currentIndex) {
            guard !reduceMotion, banners.count > 1 else { return }
            try? await Task.sleep(for: .seconds(7))
            guard !Task.isCancelled else { return }
            withAnimation(.smooth(duration: 0.6)) {
                currentID = banners[(currentIndex + 1) % banners.count].id
            }
        }
    }

    private var dots: some View {
        HStack(spacing: 6) {
            ForEach(banners.indices, id: \.self) { index in
                Capsule()
                    .fill(.white.opacity(index == currentIndex ? 1 : 0.5))
                    .frame(width: index == currentIndex ? 22 : 7, height: 7)
            }
        }
        .animation(.smooth, value: currentIndex)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.black.opacity(0.22), in: .capsule)
        .padding(.bottom, 22)
        .accessibilityHidden(true)
    }
}

private struct BannerSlide: View {
    @Environment(\.palette) private var palette
    @Environment(ContentStore.self) private var content
    let banner: Banner

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HeroText(subtitle: banner.subtitle, title: banner.title, description: banner.description)
            button
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 72)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .background {
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.62), location: 0),
                    .init(color: .black.opacity(0.18), location: 0.45),
                    .init(color: .clear, location: 0.7),
                ],
                startPoint: .bottom, endPoint: .top
            )
        }
        .background {
            RemoteImage(url: banner.imageURL) { Color.clear }
                .accessibilityHidden(true)
        }
        .clipped()
    }

    @ViewBuilder
    private var button: some View {
        if let article = content.articles.value?.first(where: { $0.id == banner.newsID }) {
            NavigationLink(value: Route.article(article, .news)) { buttonLabel }
                .buttonStyle(.plain)
        }
    }

    private var buttonLabel: some View {
        HStack(spacing: 6) {
            Text(banner.buttonText ?? "了解更多")
            Image(systemName: "arrow.right").imageScale(.small)
        }
        .font(.callout.weight(.semibold))
        .foregroundStyle(Pigment.ink)
        .padding(.horizontal, 22)
        .frame(minHeight: Layout.tapTarget)
        .background(palette.heroButton, in: .capsule)
        .contentShape(.capsule)
    }
}
