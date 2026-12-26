//
//  SealPills.swift
//  chinese_artwork
//
//  工具列裡可橫向捲動的單選，選到的以印色標示。
//

import SwiftUI

struct SealPills<Option: Hashable>: View {
    @Environment(\.palette) private var palette
    let options: [Option]
    let label: (Option) -> String
    var font = Font.subheadline.weight(.medium)
    @Binding var selection: Option

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 2) {
                ForEach(options, id: \.self) { option in
                    let isActive = option == selection
                    Button { selection = option } label: {
                        Text(label(option))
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
}
