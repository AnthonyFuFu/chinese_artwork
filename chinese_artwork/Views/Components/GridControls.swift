//
//  GridControls.swift
//  chinese_artwork
//
//  集字格與春聯的調整項目；字典的面板與設定頁共用。
//

import SwiftUI

struct GridControls: View {
    @Environment(\.palette) private var palette
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var settings: GridSettings

    var body: some View {
        VStack(spacing: 10) {
            switch settings.paper {
            case .grid: gridControls
            case .couplet: coupletControls
            }
        }
    }

    @ViewBuilder
    private var gridControls: some View {
        stepper("列數", value: $settings.columns, range: GridSettings.columnRange)
        stepper("行數", value: $settings.rows, range: GridSettings.rowRange)
        stepper("空白行", value: $settings.emptyRows, range: 0...settings.rows)
        row("格線") {
            SegmentedChoice(options: GuideStyle.allCases, label: \.label, selection: $settings.guide)
        }
        if settings.guide == .none {
            toggle("中心虛線", isOn: $settings.showsCenterLine)
        }
        row("寬高比") {
            SegmentedChoice(options: CellRatio.allCases, label: \.label, selection: $settings.ratio)
        }
        toggle("落款", isOn: $settings.signature)
        if settings.signature {
            row("落款行數") {
                SegmentedChoice(options: SignatureLines.allCases, label: \.label, selection: $settings.signatureLines)
            }
            toggle("落款虛線", isOn: $settings.showsSignatureLine)
        }
        toggle("印章", isOn: $settings.stampsSeals)
    }

    @ViewBuilder
    private var coupletControls: some View {
        row("樣式") {
            SegmentedChoice(options: CoupletKind.allCases, label: \.label, selection: $settings.couplet)
        }
        switch settings.couplet {
        case .triple:
            row("橫批") {
                SegmentedChoice(options: BannerLength.allCases, label: \.label, selection: $settings.banner)
            }
            hint("依序輸入上聯、下聯、橫批，標點會自動略過。")
        case .pair:
            hint("依序輸入上聯、下聯，標點會自動略過。")
        case .four:
            stepper("幅數", value: $settings.strips, range: GridSettings.stripRange)
            hint("每四個字一幅，由右至左排列。")
        }
    }

    private func toggle(_ label: String, isOn: Binding<Bool>) -> some View {
        Toggle(label, isOn: isOn)
            .font(.subheadline)
            .foregroundStyle(palette.ink2)
            .tint(palette.seal)
            .padding(.trailing, 2)
    }

    private func stepper(_ label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        row(label) { NumberStepper(label: label, value: value, range: range) }
    }

    /// 名稱在左、控制項在右；字級很大時改成上下排列。
    private func row(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 10))
        return layout {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(palette.ink2)
                .fixedSize()
                .frame(minWidth: 64, alignment: .leading)
            content()
        }
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(palette.ink3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
