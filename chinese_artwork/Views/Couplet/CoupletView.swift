//
//  CoupletView.swift
//  chinese_artwork
//
//  春聯選字：查春聯的文字，帶進字典的春聯紙；每個字的字形仍由使用者挑選。
//

import SwiftUI

struct CoupletView: View {
    @Environment(\.palette) private var palette
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content
    @Environment(CharacterStore.self) private var store
    @Environment(AccountStore.self) private var account

    private var couplets: [Couplet] { content.couplets.value ?? [] }

    /// 類別，依資料出現的先後。
    private var types: [String] {
        couplets.map(\.type).reduce(into: []) { result, type in
            if !result.contains(type) { result.append(type) }
        }
    }

    private var banners: [String] {
        couplets.filter { $0.type == Couplet.bannerType }.map(\.upper)
    }

    var body: some View {
        let results = SiteSearch(router.coupletText).couplets(in: couplets, type: router.coupletType)

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                PageTitle(title: "春聯選字", description: "找一副春聯，點一下就帶進春聯紙，每個字再自己挑字形。")
                Section {
                    LoadStateView(remote: content.couplets)
                    // 結果裡有上下聯時，才需要選橫批
                    if !banners.isEmpty, results.contains(where: { $0.lower != nil }) { bannerPicker }
                    if content.couplets.value != nil {
                        Text(results.isEmpty ? "沒有符合的春聯，換個字或類別試試。" : "\(results.count) 則")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                    }
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 14, alignment: .top)], spacing: 14) {
                        ForEach(results) { couplet in
                            Button { write(couplet) } label: {
                                CoupletCard(couplet: couplet, banner: couplet.banner(with: router.coupletBanner))
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("把文字帶到春聯紙")
                        }
                    }
                } header: {
                    toolbar
                }
            }
            .pageWidth()
            .padding(.bottom, 88) // 讓出客服按鈕
        }
        .dismissesKeyboardOnScroll()
    }

    // MARK: - 查詢與類別

    private var toolbar: some View {
        @Bindable var router = router

        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
                TextField("想寫的字，例如「春風」", text: $router.coupletText)
                    .textFieldStyle(.plain)
                    .submitLabel(.search)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: Layout.tapTarget)
            .background(palette.surfaceSunken, in: .capsule)

            if !types.isEmpty {
                pills(types, none: "全部", font: .subheadline.weight(.medium), selection: $router.coupletType)
            }
        }
        .padding(8)
        .glassPanel(in: .rect(cornerRadius: Radius.xl, style: .continuous))
    }

    private var bannerPicker: some View {
        @Bindable var router = router

        return VStack(alignment: .leading, spacing: 6) {
            Text("搭配橫批")
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
            pills(banners, none: "不指定", font: .brush(size: 16, relativeTo: .subheadline), selection: $router.coupletBanner)
        }
    }

    /// 可橫向捲動的單選；第一個選項代表 nil。
    private func pills(_ options: [String], none: String, font: Font, selection: Binding<String?>) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 2) {
                ForEach([nil] + options.map(Optional.some), id: \.self) { option in
                    let isActive = option == selection.wrappedValue
                    Button { selection.wrappedValue = option } label: {
                        Text(option ?? none)
                            .font(font)
                            .foregroundStyle(isActive ? palette.onSeal : palette.ink2)
                            .fixedSize()
                            .padding(.horizontal, 13)
                            .frame(minHeight: 40)
                            .background(isActive ? palette.seal : .clear, in: .capsule)
                            .contentShape(.capsule)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isActive ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func write(_ couplet: Couplet) {
        router.adjustedGrid = couplet.paper(from: router.adjustedGrid ?? account.gridDefaults, with: router.coupletBanner)
        store.query = couplet.queryText(with: router.coupletBanner)
        router.showDictionary()
    }
}

private struct CoupletCard: View {
    @Environment(\.palette) private var palette
    let couplet: Couplet
    let banner: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            detail(couplet.type)
            ForEach([couplet.upper, couplet.lower].compactMap(\.self), id: \.self) { line in
                Text(line)
                    .font(.brush(size: 20, relativeTo: .headline))
                    .tracking(1.6)
                    .foregroundStyle(palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5) // 七個字要留在同一行
            }
            if !banner.isEmpty { detail("橫批：\(banner)") }
            if let note = couplet.note { detail(note) }
            ArrowLabel(text: "帶到春聯").padding(.top, 6)
        }
        .multilineTextAlignment(.leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .contentShape(.rect)
    }

    private func detail(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(palette.ink3)
    }
}
