//
//  AppRouter.swift
//  chinese_artwork
//
//  分頁與列表篩選條件，讓首頁、頁尾與部首頁可以帶使用者到其他分頁。
//

import Observation

enum AppTab: String {
    case home, artists, artworks, dictionary, radicals
}

/// 各分頁內可推入的頁面。
enum Route: Hashable {
    case article(Article, ArticleCollection)
    case profile
    case settings
}

@Observable
final class AppRouter {
    var tab = AppTab.home
    /// nil 為全部。
    var artistPeriod: ArtistPeriod?
    var artworkCategory: ArtworkCategory?

    func showArtists(_ period: ArtistPeriod? = nil) {
        artistPeriod = period
        tab = .artists
    }

    func showArtworks(_ category: ArtworkCategory? = nil) {
        artworkCategory = category
        tab = .artworks
    }
}
