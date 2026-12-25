//
//  SettingsView.swift
//  chinese_artwork
//
//  帳號設定：色調、集字格預設值與個人資料入口。
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.palette) private var palette
    @Environment(ThemeStore.self) private var theme
    @Environment(AccountStore.self) private var account

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(title: "帳號設定", description: "變更會立即套用，並記在這台裝置。")
                VStack(alignment: .leading, spacing: 0) {
                    tones.padding(20)
                    Divider().overlay(palette.hairline)
                    gridDefaults.padding(20)
                    Divider().overlay(palette.hairline)
                    profile.padding(20)
                }
                .card()
            }
            .pageWidth()
            .padding(.bottom, 40)
        }
    }

    private func blockTitle(_ title: String, _ description: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.brush(size: 20, relativeTo: .title3))
                .foregroundStyle(palette.ink)
                .accessibilityAddTraits(.isHeader)
            if let description {
                Text(description).font(.subheadline).foregroundStyle(palette.ink3)
            }
        }
    }

    private var tones: some View {
        VStack(alignment: .leading, spacing: 20) {
            blockTitle("色調", "整個 App 的紙色、光暈與印色會一起更換。")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 126), spacing: 16)], spacing: 20) {
                ForEach(Tone.allCases) { tone in
                    let isSelected = theme.tone == tone
                    Button {
                        withAnimation(.smooth) { theme.tone = tone }
                    } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            TonePreview(isSelected: isSelected)
                                .environment(\.palette, tone.palette)
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(tone.name)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(palette.ink)
                                Text(tone.pigment)
                                    .font(.caption)
                                    .foregroundStyle(palette.ink3)
                            }
                            .lineLimit(1)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(tone.name)，\(tone.pigment)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private var gridDefaults: some View {
        @Bindable var account = account

        return VStack(alignment: .leading, spacing: 12) {
            blockTitle("集字格預設值", "每次進入字典時，集字格會以這些設定開始。")
                .padding(.bottom, 8)
            row("列數") {
                NumberStepper(label: "列數", value: $account.gridDefaults.columns, range: GridSettings.columnRange)
            }
            row("行數") {
                NumberStepper(label: "行數", value: $account.gridDefaults.rows, range: GridSettings.rowRange)
            }
            row("空白行") {
                NumberStepper(label: "空白行", value: $account.gridDefaults.emptyRows, range: 0...account.gridDefaults.rows)
            }
            row("格線") {
                SegmentedChoice(options: GuideStyle.allCases, label: \.label, selection: $account.gridDefaults.guide)
            }
            row("寬高比") {
                SegmentedChoice(options: CellRatio.allCases, label: \.label, selection: $account.gridDefaults.ratio)
            }
            Button { account.gridDefaults = GridSettings() } label: {
                Text("還原預設值")
                    .font(.subheadline)
                    .foregroundStyle(palette.ink3)
                    .frame(minHeight: Layout.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: 420, alignment: .leading)
    }

    private func row(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(palette.ink)
                .frame(width: 72, alignment: .leading)
            content()
        }
    }

    private var profile: some View {
        VStack(alignment: .leading, spacing: 16) {
            blockTitle("個人資料")
            NavigationLink(value: Route.profile) {
                HStack(spacing: 14) {
                    AvatarView(member: account.member, size: 52)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(account.member.displayName)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(palette.ink)
                        Text(account.member.email)
                            .font(.subheadline)
                            .foregroundStyle(palette.ink3)
                    }
                    .lineLimit(1)
                    Spacer(minLength: 0)
                    ArrowLabel(text: "編輯")
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}

/// 色調縮圖；外層換掉 palette 就會以該色調呈現，與實際畫面一致。
private struct TonePreview: View {
    @Environment(\.palette) private var palette
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            HeroBackground()
                .overlay(alignment: .trailing) {
                    Text("墨")
                        .font(.brushFixed(.black, size: 42))
                        .foregroundStyle(.white.opacity(0.28))
                        .fixedSize()
                        .padding(.trailing, 10)
                }
                .clipShape(.rect(cornerRadius: 9, style: .continuous))
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 6).fill(palette.surface)
                RoundedRectangle(cornerRadius: 6).fill(palette.surface)
                RoundedRectangle(cornerRadius: 7).fill(palette.sealGradient).frame(width: 24)
            }
            .frame(height: 24)
        }
        .padding(10)
        .aspectRatio(3 / 2, contentMode: .fit)
        .background {
            LinearGradient(
                colors: [palette.seal.opacity(0.2), .clear, palette.glow3.opacity(0.2)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
        .background(palette.paper)
        .clipShape(shape)
        .overlay { shape.strokeBorder(palette.hairlineStrong) }
        .overlay(alignment: .topTrailing) {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 20))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(palette.onSeal, palette.seal)
                    .padding(8)
            }
        }
        .padding(4)
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: Radius.md + 4, style: .continuous)
                    .strokeBorder(palette.seal, lineWidth: 2)
            }
        }
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.md, style: .continuous) }
}
