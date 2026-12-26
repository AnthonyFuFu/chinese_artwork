//
//  ContentView.swift
//  chinese_artwork
//
//  Created by ShengHungFu on 2026/4/3.
//
//  App 根畫面：五個分頁，並把目前色調套用到所有畫面。
//

import SwiftUI

struct ContentView: View {
    @Environment(ThemeStore.self) private var theme
    @Environment(AppRouter.self) private var router
    @Environment(AccountStore.self) private var account
    @Environment(ChatStore.self) private var chat

    var body: some View {
        @Bindable var router = router
        let palette = theme.tone.palette

        TabView(selection: $router.tab) {
            Tab("首頁", systemImage: "house", value: AppTab.home) {
                PageStack { HomeView().pageChrome() }
            }
            Tab("藝術家", systemImage: "person.2", value: AppTab.artists) {
                PageStack { ArtistListView().pageChrome() }
            }
            Tab("藝術品", systemImage: "photo.artframe", value: AppTab.artworks) {
                PageStack { ArtworkListView().pageChrome() }
            }
            Tab("字典", systemImage: "character.book.closed", value: AppTab.dictionary) {
                PageStack { DictionaryTab() }
            }
            Tab("搜尋", systemImage: "magnifyingglass", value: AppTab.search, role: .search) {
                PageStack { SearchView().pageChrome() }
            }
        }
        .environment(\.palette, palette)
        .tint(palette.seal)
        .foregroundStyle(palette.ink)
        // 介面只有繁體中文，固定用繁體中文的排版規則
        .typesettingLanguage(.init(languageCode: .chinese, script: .hanTraditional, region: .taiwan))
        .preferredColorScheme(palette.isDark ? .dark : .light)
        .task { await account.restore() }
        .task(id: account.member?.id) { await chat.watch() }
    }
}

#Preview {
    let account = AccountStore()
    ContentView()
        .environment(ThemeStore())
        .environment(account)
        .environment(ContentStore())
        .environment(CharacterStore())
        .environment(ChatStore(account: account))
        .environment(AppRouter())
}
