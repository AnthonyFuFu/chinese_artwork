//
//  DictionaryView.swift
//  chinese_artwork
//
//  書法字典：輸入想寫的字，為每一列挑一個字形，填進集字格的同一格。
//

import SwiftUI

struct DictionaryView: View {
    @Environment(\.palette) private var palette
    @Environment(CharacterStore.self) private var store
    @Environment(AccountStore.self) private var account
    @Environment(AppRouter.self) private var router

    @State private var isGridPresented = false
    /// 面板上的調整不會改到帳號設定的預設值；nil 代表還沒調整過。
    @State private var adjustedGrid: GridSettings?

    private let examples = ["永字八法", "天地玄黃", "上善若水"]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                header
                Section {
                    if store.characters.isEmpty {
                        emptyState
                    } else if store.isReady {
                        results
                    } else if store.hasFailed {
                        LoadFailedView { Task { await store.loadGlyphs() } }
                    } else {
                        LoadingView()
                    }
                } header: {
                    CharacterSearchBar()
                }
            }
            .pageWidth()
            .padding(.bottom, 88) // 讓出客服按鈕
        }
        .dismissesKeyboardOnScroll()
        .overlay(alignment: .trailing) {
            if !isGridPresented { gridHandle }
        }
        .dictionarySections()
        .pageChrome()
        .task(id: store.query) { await store.loadGlyphs() }
        .poemGridPanel(isPresented: $isGridPresented) {
            PoemGridPanel(
                glyphs: store.selections,
                settings: Binding { adjustedGrid ?? account.gridDefaults } set: { adjustedGrid = $0 },
                isPresented: $isGridPresented
            )
        }
        .onChange(of: account.gridDefaults) { adjustedGrid = nil }
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: 16) {
            PageTitle(title: "書法字典", description: "輸入想寫的字，為每一列挑一個字形，就會填進集字格的同一格。")
            Spacer(minLength: 0)
            if !store.characters.isEmpty {
                let selections = store.selections
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(selections.count { $0 != nil }, format: .number)
                        .font(.title2.bold())
                        .foregroundStyle(palette.seal)
                    Text("/ \(selections.count) 字已選")
                        .font(.subheadline)
                        .foregroundStyle(palette.ink3)
                }
                .monospacedDigit()
                .fixedSize()
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var results: some View {
        let selections = store.selections
        return LazyVStack(spacing: 0) {
            ForEach(store.results) { result in
                if result.index > 0 { Divider().overlay(palette.hairline) }
                CharacterRow(result: result, selectedID: selections[result.index]?.id, isFiltered: !store.categories.isEmpty) { glyph in
                    store.select(glyph, at: result.index)
                }
            }
        }
        .card()
    }

    private var emptyState: some View {
        VStack(spacing: 0) {
            Text(store.query.isEmpty ? "想寫哪些字？" : "「\(store.query)」裡沒有可查詢的漢字")
                .font(.brush(size: 22, relativeTo: .title2))
                .foregroundStyle(palette.ink)
            Text("在上方輸入一句話，或從這些例子開始")
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .padding(.top, 8)
            // 小螢幕或放大字級時排不下，改成直排
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { exampleButtons }
                VStack(spacing: 10) { exampleButtons }
            }
            .padding(.vertical, 24)
            shortcut("不會打的字，從部首找", to: .radicals)
            shortcut("想寫一首詩，從詩詞選", to: .poetry)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 88)
    }

    private var exampleButtons: some View {
        ForEach(examples, id: \.self) { example in
            Button { store.query = example } label: {
                Text(example)
                    .font(.brush(size: 16))
                    .foregroundStyle(palette.ink)
                    .fixedSize()
                    .padding(.horizontal, 14)
                    .frame(minHeight: Layout.tapTarget)
                    .background(palette.surface, in: .capsule)
                    .overlay { Capsule().strokeBorder(palette.hairline) }
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
        }
    }

    private func shortcut(_ text: String, to section: DictionarySection) -> some View {
        Button { router.showDictionary(section) } label: {
            ArrowLabel(text: text)
                .frame(minHeight: Layout.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    /// 收合時貼在右側的把手。
    private var gridHandle: some View {
        Button { isGridPresented = true } label: {
            VStack(spacing: 4) {
                Image(systemName: "chevron.left").font(.footnote.weight(.semibold))
                VStack(spacing: 1) {
                    ForEach(["集", "字", "格"], id: \.self) { Text($0).font(.brushFixed(size: 13)) }
                }
            }
            .foregroundStyle(palette.ink)
            .padding(.vertical, 12)
            .frame(width: 36)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassPanel(in: .capsule)
        .padding(.trailing, 6)
        .accessibilityLabel("展開集字格")
    }
}

private extension View {
    /// 寬螢幕停靠在右側，iPhone 上則是可半展開的面板；visionOS 沒有 inspector，改用 sheet。
    @ViewBuilder
    func poemGridPanel(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> some View) -> some View {
        #if os(visionOS)
        sheet(isPresented: isPresented, content: content)
        #else
        inspector(isPresented: isPresented) {
            content()
                .inspectorColumnWidth(min: 300, ideal: 360, max: 600)
                .presentationDetents([.medium, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
        #endif
    }
}
