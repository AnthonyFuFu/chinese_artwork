//
//  RadicalView.swift
//  chinese_artwork
//
//  部首檢字：選部首、點字，收集好要寫的字，再一次帶到字典挑字形。
//

import SwiftUI

struct RadicalView: View {
    @Environment(ContentStore.self) private var content

    var body: some View {
        if let index = content.radicals.value {
            RadicalBrowser(radicalIndex: index)
        } else {
            LoadStateView(remote: content.radicals)
                .frame(maxHeight: .infinity)
        }
    }
}

private struct RadicalBrowser: View {
    @Environment(\.palette) private var palette
    @Environment(CharacterStore.self) private var store

    let radicalIndex: RadicalIndex

    /// 篩選的筆畫數，nil 為全部。
    @State private var strokes: Int?
    @State private var selectedID = "水"
    @State private var lookup = ""
    @State private var lookupMissed = false
    @State private var isWide = false

    private static let detailID = "detail"

    private var selected: Radical? {
        radicalIndex.radicals.first { $0.id == selectedID }
    }

    private var visibleGroups: [RadicalStrokeGroup] {
        radicalIndex.strokeGroups.filter { strokes == nil || $0.strokes == strokes }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16, pinnedViews: .sectionHeaders) {
                    PageTitle(title: "部首檢字", description: "選部首、點字，收集好要寫的字，再一次帶到字典挑字形。")
                    Section {
                        if lookupMissed {
                            Text("字典裡查不到這個字，請改用筆畫找部首。")
                                .font(.subheadline)
                                .foregroundStyle(palette.seal)
                        }
                        if isWide {
                            HStack(alignment: .top, spacing: 32) {
                                index(proxy)
                                if let selected { detail(selected).frame(width: 380) }
                            }
                        } else {
                            if let selected { detail(selected) }
                            index(proxy)
                        }
                    } header: {
                        toolbar(proxy)
                    }
                }
                .pageWidth()
                .padding(.bottom, 16)
            }
            .dismissesKeyboardOnScroll()
        }
        .onGeometryChange(for: Bool.self) { $0.size.width > 900 } action: { isWide = $0 }
        .safeAreaInset(edge: .bottom) { PickedTray() }
    }

    // MARK: - 反查與筆畫篩選

    private func toolbar(_ proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
                TextField("輸入一個字，反查部首", text: $lookup)
                    .textFieldStyle(.plain)
                    .onChange(of: lookup) { findRadical(proxy) }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: Layout.tapTarget)
            .background(palette.surfaceSunken, in: .capsule)

            ScrollView(.horizontal) {
                HStack(spacing: 2) {
                    strokeButton("全部", value: nil)
                    ForEach(radicalIndex.strokeGroups) { group in
                        strokeButton("\(group.strokes)", value: group.strokes)
                            .accessibilityLabel(group.label)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
        .padding(8)
        .glassPanel(in: .rect(cornerRadius: 28, style: .continuous))
    }

    private func strokeButton(_ title: String, value: Int?) -> some View {
        let isActive = strokes == value
        return Button { strokes = value } label: {
            Text(title)
                .font(.subheadline.weight(isActive ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(isActive ? palette.onSeal : palette.ink2)
                .padding(.horizontal, 9)
                .frame(minWidth: 36, minHeight: 38)
                .background(isActive ? palette.seal : .clear, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    /// 以輸入的最後一個漢字反查；輸入法組字中還沒有漢字，不會誤判為查不到。
    private func findRadical(_ proxy: ScrollViewProxy) {
        guard let character = splitHan(lookup).last else {
            lookupMissed = false
            return
        }
        let found = radicalIndex.radical(containing: character)
        lookupMissed = found == nil
        if let found {
            strokes = nil
            select(found, proxy)
        }
    }

    // MARK: - 部首表

    private func index(_ proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ForEach(visibleGroups) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.label)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(palette.ink3)
                        .accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 6)], spacing: 6) {
                        ForEach(group.radicals) { radicalButton($0, proxy) }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func radicalButton(_ radical: Radical, _ proxy: ScrollViewProxy) -> some View {
        let isActive = radical.id == selectedID
        return Button { select(radical, proxy) } label: {
            Text(radical.radical)
                .font(.brushFixed(size: 26))
                .frame(maxWidth: .infinity, minHeight: 54)
                .overlay(alignment: .bottomTrailing) {
                    Text(radical.variants)
                        .font(.brushFixed(size: 11))
                        .opacity(0.6)
                        .padding(4)
                }
                .foregroundStyle(isActive ? palette.onSeal : palette.ink)
                .background(isActive ? palette.seal : .clear, in: .rect(cornerRadius: Radius.sm, style: .continuous))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(radical.radical)部")
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private func select(_ radical: Radical, _ proxy: ScrollViewProxy) {
        selectedID = radical.id
        // 窄螢幕時字表排在部首表上方，捲過去才看得到結果；錨點留出固定搜尋列的高度
        if !isWide {
            withAnimation { proxy.scrollTo(Self.detailID, anchor: UnitPoint(x: 0.5, y: 0.35)) }
        }
    }

    // MARK: - 所屬的字

    private func detail(_ selected: Radical) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                CharacterTile(character: selected.radical, size: 76)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(selected.radical)部")
                        .font(.brush(size: 21, relativeTo: .title3))
                        .foregroundStyle(palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(selected.strokes) 畫・\(selected.count) 個字")
                        .font(.subheadline)
                        .foregroundStyle(palette.ink3)
                    if !selected.variants.isEmpty {
                        Text("偏旁寫作 \(selected.variants)")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                    }
                }
            }
            .padding(20)

            Divider().overlay(palette.hairline)

            ScrollView {
                characterGroups(of: selected).padding(.horizontal, 16).padding(.bottom, 20)
            }
            .id(selected.id) // 換部首時回到最上方
            .frame(height: isWide ? 480 : 260)
        }
        .card()
        .id(Self.detailID)
    }

    private func characterGroups(of selected: Radical) -> some View {
        let picked = Set(store.characters)
        return LazyVStack(alignment: .leading, spacing: 4) {
            if selected.groups.isEmpty {
                Text("字典還沒有收錄這個部首的字。")
                    .font(.subheadline)
                    .foregroundStyle(palette.ink3)
                    .padding(.top, 24)
            }
            ForEach(selected.groups) { group in
                Text(group.label)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(palette.ink3)
                    .padding(.top, 14)
                    .padding(.horizontal, 4)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 0)], spacing: 0) {
                    ForEach(group.characters, id: \.self) { character in
                        let isPicked = picked.contains(character)
                        Button { store.append(character) } label: {
                            Text(character)
                                .font(.brushFixed(isPicked ? .black : .medium, size: 22))
                                .foregroundStyle(isPicked ? palette.seal : palette.ink)
                                .frame(maxWidth: .infinity, minHeight: Layout.tapTarget)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("加入 \(character)")
                    }
                }
            }
        }
    }
}

/// 底部的「要寫的字」，與字典頁共用同一份文字。
private struct PickedTray: View {
    @Environment(\.palette) private var palette
    @Environment(CharacterStore.self) private var store
    @Environment(AppRouter.self) private var router

    var body: some View {
        let characters = store.characters

        HStack(spacing: 12) {
            if characters.isEmpty {
                Text("點選上方的字，就會依序排在這裡")
                    .font(.subheadline)
                    .foregroundStyle(palette.ink3)
                Spacer(minLength: 0)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 4) {
                        ForEach(Array(characters.enumerated()), id: \.offset) { index, character in
                            Button { store.remove(at: index) } label: {
                                Text(character)
                                    .font(.brushFixed(size: 22))
                                    .foregroundStyle(palette.ink)
                                    .frame(width: 42, height: 42)
                                    .background(palette.surface)
                                    .overlay { Rectangle().strokeBorder(palette.seal.opacity(0.45)) }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("移除 \(character)")
                            .contextMenu {
                                Button("清空", systemImage: "trash", role: .destructive) { store.clear() }
                            }
                        }
                    }
                }
                .defaultScrollAnchor(.trailing, for: .sizeChanges) // 新加入的字保持可見
                .scrollIndicators(.hidden)
                Button("查 \(characters.count) 個字的字形") { router.showDictionary() }
                    .buttonStyle(SealButtonStyle(height: 46, padding: 16))
                    .fixedSize()
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 9)
        .frame(minHeight: 64)
        .glassPanel(in: .capsule)
        .padding(.leading, Layout.gutter)
        .padding(.trailing, 78) // 讓出客服按鈕
        .padding(.bottom, 8)
        .frame(maxWidth: Layout.maxWidth)
    }
}
