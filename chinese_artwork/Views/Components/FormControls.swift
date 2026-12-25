//
//  FormControls.swift
//  chinese_artwork
//
//  設定用的小元件：加減數字與分段選擇，帳號設定與集字格共用。
//

import SwiftUI

struct NumberStepper: View {
    @Environment(\.palette) private var palette
    let label: String
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 0) {
            button("minus", delta: -1)
            Text(value, format: .number)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
            button("plus", delta: 1)
        }
        .padding(.horizontal, 2)
        .background(palette.surfaceSunken, in: .capsule)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue("\(value)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(1)
            case .decrement: step(-1)
            @unknown default: break
            }
        }
    }

    private func button(_ symbol: String, delta: Int) -> some View {
        Button { step(delta) } label: {
            Image(systemName: symbol)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(palette.ink2)
                .frame(minWidth: 40, minHeight: 40)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(!range.contains(value + delta))
        .opacity(range.contains(value + delta) ? 1 : 0.35)
    }

    private func step(_ delta: Int) {
        if range.contains(value + delta) { value += delta }
    }
}

struct SegmentedChoice<Value: Hashable & Identifiable>: View {
    @Environment(\.palette) private var palette
    let options: [Value]
    let label: (Value) -> String
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options) { option in
                let isActive = option == selection
                Button { selection = option } label: {
                    Text(label(option))
                        .font(.footnote.weight(isActive ? .semibold : .medium))
                        .foregroundStyle(isActive ? palette.seal : palette.ink2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6) // 字級放大時縮小，不超出外框
                        .padding(.horizontal, 4)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background {
                            if isActive {
                                Capsule()
                                    .fill(palette.surface)
                                    .shadow(color: palette.shadow.opacity(0.08), radius: 2, y: 1)
                            }
                        }
                        .contentShape(.capsule)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isActive ? .isSelected : [])
            }
        }
        .padding(3)
        .background(palette.surfaceSunken, in: .capsule)
    }
}
