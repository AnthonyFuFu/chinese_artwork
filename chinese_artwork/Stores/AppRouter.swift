//
//  AppRouter.swift
//  chinese_artwork
//
//  分頁與列表篩選條件，讓首頁、頁尾、部首、詩詞、春聯與雅稱可以帶使用者到其他分頁。
//

import Observation

enum AppTab: String {
    case home, artists, artworks, dictionary, search
}

/// 字典分頁裡的五個工具，對應網站工作區的側邊選單。
enum DictionarySection: String, CaseIterable, Identifiable {
    case characters = "字典"
    case radicals = "部首"
    case poetry = "詩詞"
    case couplets = "春聯"
    case aliases = "雅稱"

    var id: String { rawValue }
}

/// 字典正在查的文字：正文，或寫在空白行的落款。
enum WritingPart: String, CaseIterable, Identifiable {
    case main = "正文"
    case signature = "落款"

    var id: String { rawValue }
}

/// 各分頁內可推入的頁面。
enum Route: Hashable {
    case article(Article, ArticleCollection)
    case sitePage(SitePage)
    case resident(ResidentArtist.ID)
    case messages
    case chat(ChatTarget)
    case profile
    /// 登入後回到前一頁。
    case logIn
    case settings
    case feedback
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
    /// 春聯頁的關鍵字、類別與選來搭配的橫批；nil 為全部與不指定。
    var coupletText = ""
    var coupletType: String?
    var coupletBanner: String?
    /// 雅稱頁的關鍵字與選過的月份；nil 為還沒選，看第一個。
    var aliasText = ""
    var aliasPeriod: String?
    /// 集字格與春聯面板上的調整，不會改到設定頁的預設值；nil 代表還沒調整過。
    var adjustedGrid: GridSettings?
    /// 落款的文字與字形，和正文（環境裡的 CharacterStore）分開。
    let signature = CharacterStore()
    /// 開啟落款時才有作用。
    var writingPart = WritingPart.main

    /// 帶著新的文字到字典；帶來的是正文，落款由呼叫端再指定。
    func showDictionary(_ section: DictionarySection = .characters) {
        writingPart = .main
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
