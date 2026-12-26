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
    /// 落款有兩行時，各有一個輸入框。
    let lines: SignatureLines
    @Environment(ContentStore.self) private var content

    /// 按下「查字」才送出，輸入法選字途中不會一直換結果。
    @State private var draft = ""
    /// 落款的第二行。
    @State private var secondDraft = ""
    @FocusState private var focusedLine: SignatureLines?

    private var isSigning: Bool { part?.wrappedValue == .signature }

    var body: some View {
        VStack(spacing: 4) {
            if let part {
                SegmentedChoice(options: WritingPart.allCases, label: \.rawValue, selection: part)
                    .frame(maxWidth: 420)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if lines == .two {
                field("落款第一行", text: $draft, line: .one)
                field("落款第二行", text: $secondDraft, line: .two)
            } else {
                field(isSigning ? "輸入落款的字" : "輸入想寫的字", text: $draft, line: .one)
            }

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
        .onChange(of: store.query, initial: true, readQuery)
        .onChange(of: part?.wrappedValue, readQuery)
        .onChange(of: lines, readQuery)
    }

    /// 查字的按鈕在最後一個輸入框裡。
    private func field(_ hint: String, text: Binding<String>, line: SignatureLines) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(palette.ink3)
            TextField(hint, text: text)
                .textFieldStyle(.plain)
                .focused($focusedLine, equals: line)
                .submitLabel(.search)
                .onSubmit(search)
            if line == lines {
                Button("查字", action: search)
                    .buttonStyle(SealButtonStyle(height: 36, padding: 16))
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .frame(minHeight: Layout.tapTarget)
        .background(palette.surfaceSunken, in: .capsule)
    }

    private func readQuery() {
        guard isSigning else {
            draft = store.query
            return
        }
        let (first, second) = SignatureText.split(store.query)
        draft = lines == .two ? first : first + second
        secondDraft = lines == .two ? second : ""
    }

    private func search() {
        store.query = isSigning ? SignatureText.join(draft, secondDraft) : draft
        focusedLine = nil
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
