//
//  DictionaryView.swift
//  chinese_artwork
//
//  書法字典：輸入想寫的字，為每一列挑一個字形，填進集字格或春聯的同一個位置。
//

import SwiftUI

struct DictionaryView: View {
    @Environment(\.palette) private var palette
    @Environment(CharacterStore.self) private var characters
    @Environment(AccountStore.self) private var account
    @Environment(AppRouter.self) private var router

    @Environment(\.openRoute) private var openRoute
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var isGridPresented = false

    private var gridSettings: GridSettings { router.adjustedGrid ?? account.gridDefaults }
    private var isSigning: Bool { gridSettings.hasSignature && router.writingPart == .signature }
    /// 正在查的文字：正文或落款。
    private var store: CharacterStore { isSigning ? router.signature : characters }

    private let examples = ["永字八法", "天地玄黃", "上善若水"]

    var body: some View {
        @Bindable var router = router
        let paper = PaperLayout(gridSettings)
        let hasSignature = gridSettings.hasSignature
        let signatureLengths = SignatureText.lengths(of: router.signature.query, gridSettings)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                header
                Section {
                    if isSigning, store.query.isEmpty {
                        signatureEmptyState
                    } else if store.characters.isEmpty {
                        emptyState
                    } else if store.isReady {
                        results(in: isSigning ? paper.placeSignature(signatureLengths) : paper.cells)
                    } else if store.hasFailed {
                        LoadFailedView { Task { await store.loadGlyphs() } }
                    } else {
                        LoadingView()
                    }
                } header: {
                    CharacterSearchBar(store: store, part: hasSignature ? $router.writingPart : nil, lines: isSigning ? gridSettings.signatureLines : .one)
                }
            }
            .pageWidth()
            .padding(.bottom, isGridPresented ? 88 : 16) // 讓出客服按鈕；收合的集字格已和它並排
        }
        .dismissesKeyboardOnScroll()
        .safeAreaInset(edge: .bottom) {
            if !isGridPresented {
                PoemGridBar(
                    paper: gridSettings.paper,
                    glyphs: characters.selections + (hasSignature ? router.signature.selections : []),
                    capacity: paper.cells.count + paper.signature.joined().count
                ) {
                    isGridPresented = true
                }
                .padding(.leading, Layout.gutter)
                .padding(.trailing, 74) // 讓出客服按鈕
                .padding(.bottom, 15)
            }
        }
        .dictionarySections()
        .pageChrome()
        .task(id: characters.query) { await characters.loadGlyphs() }
        .task(id: router.signature.query) { await router.signature.loadGlyphs() }
        .poemGridPanel(isPresented: $isGridPresented, isCompact: sizeClass == .compact) {
            PoemGridPanel(
                layout: paper,
                glyphs: characters.selections,
                signature: router.signature.selections,
                signatureLengths: signatureLengths,
                settings: Binding { gridSettings } set: { settings in
                    // 剛開啟落款，接著就要輸入落款的字
                    if settings.signature, !gridSettings.signature { router.writingPart = .signature }
                    router.adjustedGrid = settings
                },
                isPresented: $isGridPresented,
                onSign: {
                    router.writingPart = .signature
                    if coversResults { isGridPresented = false }
                },
                onAccount: {
                    isGridPresented = false
                    openRoute(.profile)
                }
            ) {
                isGridPresented = false
                router.showDictionary(.couplets)
            }
        }
    }

    /// 集字格打開時蓋住字形，而不是停靠在右側。
    private var coversResults: Bool {
        #if os(visionOS)
        true
        #else
        sizeClass == .compact
        #endif
    }

    private var header: some View {
        HStack(alignment: .bottom, spacing: 16) {
            PageTitle(title: "書法字典", description: "輸入想寫的字，為每一列挑一個字形，就會填進集字格或春聯的同一個位置。")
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

    private func results(in cells: [PaperLayout.Cell?]) -> some View {
        let selections = store.selections
        return LazyVStack(spacing: 0) {
            ForEach(store.results) { result in
                if result.index > 0 { Divider().overlay(palette.hairline) }
                CharacterRow(
                    result: result,
                    position: result.index < cells.count ? cells[result.index]?.label : nil,
                    selectedID: selections[result.index]?.id,
                    isFiltered: !store.categories.isEmpty
                ) { glyph in
                    store.select(glyph, at: result.index)
                }
            }
        }
        .card()
    }

    private var signatureEmptyState: some View {
        VStack(spacing: 0) {
            Text("落款要寫什麼？")
                .font(.brush(size: 22, relativeTo: .title2))
                .foregroundStyle(palette.ink)
            Text("在上方輸入日期、姓名等小字，會寫在集字格的空白行")
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .padding(.vertical, 8)
            shortcut("找月份與節日的雅稱", to: .aliases)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 88)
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
            shortcut("想寫春聯，從現成的選", to: .couplets)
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
}

private extension View {
    /// 寬螢幕停靠在右側，與字形並排；iPhone 上是整頁。visionOS 沒有 inspector，一律用 sheet。
    @ViewBuilder
    func poemGridPanel(
        isPresented: Binding<Bool>, isCompact: Bool, @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        #if os(visionOS)
        sheet(isPresented: isPresented, content: content)
        #else
        sheet(isPresented: Binding { isCompact && isPresented.wrappedValue } set: { isPresented.wrappedValue = $0 }) {
            content().presentationDetents([.large])
        }
        .inspector(isPresented: Binding { !isCompact && isPresented.wrappedValue } set: { if !isCompact { isPresented.wrappedValue = $0 } }) {
            content().inspectorColumnWidth(min: 280, ideal: 320, max: 600)
        }
        #endif
    }
}
