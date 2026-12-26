//
//  CharacterSearchBar.swift
//  chinese_artwork
//
//  字典的搜尋列與書體篩選，捲動時固定在上方。
//

import SwiftUI

struct CharacterSearchBar: View {
    @Environment(\.palette) private var palette
    /// 正文或落款的文字。
    let store: CharacterStore
    /// 正文與落款的切換；沒有開啟落款時為 nil。
    let part: Binding<WritingPart>?
    @Environment(ContentStore.self) private var content

    /// 按下「查字」才送出，輸入法選字途中不會一直換結果。
    @State private var draft = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(spacing: 4) {
            if let part {
                SegmentedChoice(options: WritingPart.allCases, label: \.rawValue, selection: part)
                    .frame(maxWidth: 420)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
                TextField(part?.wrappedValue == .signature ? "輸入落款的字" : "輸入想寫的字", text: $draft)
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
        .onChange(of: part?.wrappedValue) { draft = store.query }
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
