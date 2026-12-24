//
//  CharacterSearchBar.swift
//  chinese_artwork
//
//  字典的搜尋列與書體篩選，捲動時固定在上方。
//

import SwiftUI

struct CharacterSearchBar: View {
    @Environment(\.palette) private var palette
    @Environment(CharacterStore.self) private var store
    @Environment(ContentStore.self) private var content

    /// 按下「查字」才送出，輸入法選字途中不會一直換結果。
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
                TextField("輸入想寫的字", text: $draft)
                    .textFieldStyle(.plain)
                    .focused($isFocused)
                    .submitLabel(.search)
                    .onSubmit(search)
                Button("查字", action: search)
                    .buttonStyle(SealButtonStyle(height: 36, padding: 16))
            }
            .padding(.leading, 14)
            .padding(.trailing, 4)
            .frame(minHeight: Layout.tapTarget)
            .background(palette.surfaceSunken, in: .capsule)

            ScrollView(.horizontal) {
                HStack(spacing: 4) {
                    ForEach(content.scriptStyles.value ?? [], id: \.self) { chip($0) }
                }
            }
            .scrollIndicators(.hidden)
            .onAppear { content.scriptStyles.load() }
        }
        .padding(8)
        .glassPanel(in: .rect(cornerRadius: Radius.xl, style: .continuous))
        .onChange(of: store.query, initial: true) { draft = store.query }
    }

    private func search() {
        store.query = draft
        isFocused = false
    }

    private func chip(_ style: String) -> some View {
        let isOn = store.categories.contains(style)
        return Button {
            withAnimation(.snappy) { store.toggle(style) }
        } label: {
            HStack(spacing: 4) {
                if isOn { Image(systemName: "checkmark").font(.caption.weight(.bold)) }
                Text(style).font(.brush(size: 15, relativeTo: .subheadline))
            }
            .foregroundStyle(isOn ? palette.onSeal : palette.ink2)
            .padding(.horizontal, 12)
            .frame(minHeight: 38)
            .background(isOn ? palette.seal : .clear, in: .capsule)
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
