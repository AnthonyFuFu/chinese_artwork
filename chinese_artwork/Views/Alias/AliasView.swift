//
//  AliasView.swift
//  chinese_artwork
//
//  月份雅稱：依月份瀏覽，輸入文字時查全部；點一個就帶到字典，開啟落款時接在落款的後面。
//

import SwiftUI

struct AliasView: View {
    @Environment(\.palette) private var palette
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content
    @Environment(CharacterStore.self) private var store
    @Environment(AccountStore.self) private var account

    private var hasSignature: Bool { (router.adjustedGrid ?? account.gridDefaults).hasSignature }

    /// 十二個月與季節、其他，依資料出現的先後。
    private var periods: [String] {
        (content.aliases.value ?? []).map(\.period).reduce(into: []) { result, period in
            if result.last != period { result.append(period) }
        }
    }

    /// 正在看的月份；輸入文字時查全部，為 nil。
    private var period: String? {
        let isSearching = !router.aliasText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return isSearching ? nil : router.aliasPeriod ?? periods.first
    }

    private var results: [AliasGroup] {
        let groups = content.aliases.value ?? []
        guard let period else { return SiteSearch(router.aliasText).aliases(in: groups) }
        return groups.filter { $0.period == period }
    }

    var body: some View {
        let results = self.results

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                PageTitle(
                    title: "月份雅稱",
                    description: "農曆月份、節氣與節日的別稱，適合寫在落款；" + (hasSignature ? "點一個就接在落款的文字後面。" : "點一個就帶到字典挑字形。")
                )
                Section {
                    LoadStateView(remote: content.aliases)
                    if content.aliases.value != nil {
                        let count = results.reduce(0) { $0 + $1.names.count }
                        Text(count == 0 ? "沒有符合的雅稱，換個字或月份試試。" : "\(count) 個雅稱")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                    }
                    ForEach(results) { group in
                        AliasCard(group: group, onWrite: write)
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

    private func write(_ name: String) {
        router.showDictionary()
        if hasSignature {
            router.signature.query += name
            router.writingPart = .signature
        } else {
            store.query = name
        }
    }

    private var toolbar: some View {
        @Bindable var router = router
        let selection = Binding<String?> { period } set: { period in
            router.aliasPeriod = period
            router.aliasText = "" // 選月份就離開搜尋
        }

        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
                TextField("查雅稱，例如「中秋」", text: $router.aliasText)
                    .textFieldStyle(.plain)
                    .submitLabel(.search)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: Layout.tapTarget)
            .background(palette.surfaceSunken, in: .capsule)

            if !periods.isEmpty {
                SealPills(options: periods.map(Optional.some), label: { $0 ?? "" }, selection: selection)
            }
        }
        .padding(8)
        .glassPanel(in: .rect(cornerRadius: Radius.xl, style: .continuous))
    }
}

private struct AliasCard: View {
    @Environment(\.palette) private var palette
    /// 每一格的最小寬度，跟著系統字級放大。
    @ScaledMetric private var minimumWidth: CGFloat = 92
    let group: AliasGroup
    let onWrite: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(group.title)
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: minimumWidth), spacing: 8, alignment: .top)], spacing: 8) {
                ForEach(group.names) { alias in
                    Button { onWrite(alias.name) } label: { tile(alias) }
                        .buttonStyle(.plain)
                        .accessibilityHint("帶到字典")
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func tile(_ alias: AliasGroup.Alias) -> some View {
        VStack(spacing: 2) {
            Text(alias.name)
                .font(.brush(size: 18, relativeTo: .body))
                .foregroundStyle(palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            if let note = alias.note {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: Layout.tapTarget)
        .background(palette.surfaceSunken, in: .rect(cornerRadius: Radius.md, style: .continuous))
        .contentShape(.rect)
    }
}
