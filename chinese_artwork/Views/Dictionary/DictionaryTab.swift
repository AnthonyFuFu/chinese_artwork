//
//  DictionaryTab.swift
//  chinese_artwork
//
//  字典分頁：上方切換字典、部首、詩詞、春聯與雅稱。
//

import SwiftUI

struct DictionaryTab: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        switch router.dictionarySection {
        case .characters: DictionaryView()
        case .radicals: RadicalView().dictionarySections().pageChrome()
        case .poetry: PoetryView().dictionarySections().pageChrome()
        case .couplets: CoupletView().dictionarySections().pageChrome()
        case .aliases: AliasView().dictionarySections().pageChrome()
        }
    }
}

extension View {
    /// 固定在頁面上方的切換列。字典頁有側邊面板，須在加上面板之前套用。
    func dictionarySections() -> some View {
        safeAreaInset(edge: .top) { DictionarySectionPicker() }
    }
}

private struct DictionarySectionPicker: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var router = router

        SegmentedChoice(options: DictionarySection.allCases, label: \.rawValue, selection: $router.dictionarySection)
            .frame(maxWidth: 400)
            .padding(4)
            .glassPanel(in: .capsule)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
    }
}
