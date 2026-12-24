//
//  FilterTabs.swift
//  chinese_artwork
//
//  膠囊形的篩選分頁；第一個選項固定為「全部」。
//

import SwiftUI

struct FilterTabs<Value: Hashable>: View {
    @Environment(\.palette) private var palette
    let options: [Value]
    let label: (Value) -> String
    /// nil 為全部。
    @Binding var selection: Value?

    var body: some View {
        HStack(spacing: 2) {
            tab("全部", value: nil)
            ForEach(options, id: \.self) { option in
                tab(label(option), value: option)
            }
        }
        .padding(4)
        .background(palette.surfaceSunken, in: .capsule)
    }

    private func tab(_ title: String, value: Value?) -> some View {
        let isActive = selection == value
        return Button {
            withAnimation(.snappy) { selection = value }
        } label: {
            Text(title)
                .font(.subheadline.weight(isActive ? .semibold : .medium))
                .foregroundStyle(isActive ? palette.ink : palette.ink2)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .background {
                    if isActive {
                        Capsule()
                            .fill(palette.surface)
                            .shadow(color: palette.shadow.opacity(0.08), radius: 4, y: 2)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
