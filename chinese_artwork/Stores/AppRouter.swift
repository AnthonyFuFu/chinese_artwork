//
//  AppRouter.swift
//  chinese_artwork
//
//  分頁與列表篩選條件，讓首頁、頁尾、部首與詩詞可以帶使用者到其他分頁。
//

import Observation

enum AppTab: String {
    case home, artists, artworks, dictionary, search
}

/// 字典分頁裡的三個工具，對應網站工作區的側邊選單。
enum DictionarySection: String, CaseIterable, Identifiable {
    case characters = "字典"
    case radicals = "部首"
    case poetry = "詩詞"

    var id: String { rawValue }
}

/// 各分頁內可推入的頁面。
enum Route: Hashable {
    case article(Article, ArticleCollection)
    case sitePage(SitePage)
    case profile
    case settings
}

@Observable
final class AppRouter {
    var tab = AppTab.home
    /// nil 為全部。
    var artistPeriod: ArtistPeriod?
    var artworkCategory: ArtworkCategory?
    var dictionarySection = DictionarySection.characters
    /// 詩詞頁選到的朝代與作者；nil 時採預設。
    var dynastyID: Dynasty.ID?
    var poetID: Poet.ID?

    func showDictionary(_ section: DictionarySection = .characters) {
        dictionarySection = section
        tab = .dictionary
    }

    func showArtists(_ period: ArtistPeriod? = nil) {
        artistPeriod = period
        tab = .artists
    }

    func showArtworks(_ category: ArtworkCategory? = nil) {
        artworkCategory = category
        tab = .artworks
    }
}
