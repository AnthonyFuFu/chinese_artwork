//
//  PoetryView.swift
//  chinese_artwork
//
//  詩詞選字：選朝代、選作者，點一首詩就把整首的字帶到字典。
//

import SwiftUI

struct PoetryView: View {
    @Environment(\.palette) private var palette
    @Environment(AppRouter.self) private var router
    @Environment(ContentStore.self) private var content
    @Environment(CharacterStore.self) private var store

    @State private var isWide = false

    /// 還沒選過朝代時先顯示的朝代。
    private static let defaultDynasty = "唐"

    private var dynasties: [Dynasty] { content.dynasties.value ?? [] }

    private var dynasty: Dynasty? {
        dynasties.first { $0.id == router.dynastyID }
            ?? dynasties.first { $0.name == Self.defaultDynasty }
            ?? dynasties.first
    }

    private var poet: Poet? {
        let authors = dynasty?.authors ?? []
        return authors.first { $0.id == router.poetID } ?? authors.first
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                PageTitle(title: "詩詞選字", description: "選朝代、選作者，點一首詩，整首的字就會帶到字典。")
                LoadStateView(remote: content.dynasties)
                if let dynasty, let poet {
                    Section {
                        Text(dynasty.description ?? "")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                        if isWide {
                            HStack(alignment: .top, spacing: 32) {
                                poets(of: dynasty, selected: poet).frame(width: 180)
                                works(of: poet)
                            }
                        } else {
                            poets(of: dynasty, selected: poet)
                            works(of: poet)
                        }
                    } header: {
                        dynastyBar(selected: dynasty)
                    }
                }
            }
            .pageWidth()
            .padding(.bottom, 88) // 讓出客服按鈕
        }
        .onGeometryChange(for: Bool.self) { $0.size.width > 900 } action: { isWide = $0 }
    }

    // MARK: - 朝代

    private func dynastyBar(selected: Dynasty) -> some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 2) {
                    ForEach(dynasties) { item in
                        dynastyButton(item, isActive: item.id == selected.id)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .onAppear { proxy.scrollTo(selected.id, anchor: .center) }
        }
        .padding(8)
        .glassPanel(in: .capsule)
    }

    private func dynastyButton(_ item: Dynasty, isActive: Bool) -> some View {
        Button {
            router.dynastyID = item.id
            router.poetID = nil
        } label: {
            Text(item.name)
                .font(.brush(size: 17, relativeTo: .headline))
                .foregroundStyle(isActive ? palette.onSeal : palette.ink2)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(minWidth: 46, minHeight: 40)
                .background(isActive ? palette.seal : .clear, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    // MARK: - 作者

    private func poets(of dynasty: Dynasty, selected: Poet) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 104), spacing: 6)], spacing: 6) {
            ForEach(dynasty.authors) { item in
                let isActive = item.id == selected.id
                Button { router.poetID = item.id } label: {
                    HStack(spacing: 4) {
                        Text(item.name)
                            .font(.subheadline.weight(isActive ? .bold : .medium))
                            .foregroundStyle(isActive ? palette.onSeal : palette.ink)
                        Spacer(minLength: 0)
                        Text(item.poems.count, format: .number)
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(isActive ? palette.onSeal : palette.ink3)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.horizontal, 12)
                    .frame(minHeight: Layout.tapTarget)
                    .background(
                        isActive ? palette.seal : palette.surfaceSunken,
                        in: .rect(cornerRadius: Radius.sm, style: .continuous)
                    )
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(item.name)，\(item.poems.count) 首")
                .accessibilityAddTraits(isActive ? .isSelected : [])
            }
        }
    }

    // MARK: - 詩詞

    private func works(of poet: Poet) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(poet.name)
                        .font(.brush(size: 24, relativeTo: .title2))
                        .foregroundStyle(palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(poet.aliases)
                        .font(.subheadline)
                        .foregroundStyle(palette.ink3)
                }
                Text(poet.description ?? "")
                    .font(.subheadline)
                    .lineSpacing(5)
                    .foregroundStyle(palette.ink2)
            }
            .padding(.top, 8)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16, alignment: .top)], spacing: 16) {
                ForEach(poet.poems) { poem in
                    Button { write(poem) } label: { PoemCard(poem: poem) }
                        .buttonStyle(.plain)
                        .accessibilityHint("把整首的字帶到字典")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func write(_ poem: Poem) {
        store.query = poem.queryText
        router.showDictionary()
    }
}

private struct PoemCard: View {
    @Environment(\.palette) private var palette
    let poem: Poem

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(poem.title)
                    .font(.brush(size: 18, relativeTo: .headline))
                    .foregroundStyle(palette.ink)
                Spacer(minLength: 12)
                Text(poem.category ?? "")
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
                    .fixedSize()
            }
            Text(poem.content)
                .font(.brush(.medium, size: 16))
                .lineSpacing(10)
                .foregroundStyle(palette.ink)
            ArrowLabel(text: "帶到查字")
        }
        .multilineTextAlignment(.leading)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .contentShape(.rect)
    }
}
