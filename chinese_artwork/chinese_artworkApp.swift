//
//  chinese_artworkApp.swift
//  chinese_artwork
//
//  Created by ShengHungFu on 2026/4/3.
//

import SwiftUI

@main
struct chinese_artworkApp: App {
    @State private var theme = ThemeStore()
    @State private var account: AccountStore
    @State private var content = ContentStore()
    @State private var characters = CharacterStore()
    @State private var chat: ChatStore
    @State private var router = AppRouter()

    init() {
        let account = AccountStore()
        _account = State(initialValue: account)
        _chat = State(initialValue: ChatStore(account: account))
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(theme)
                .environment(account)
                .environment(content)
                .environment(characters)
                .environment(chat)
                .environment(router)
        }
    }
}
