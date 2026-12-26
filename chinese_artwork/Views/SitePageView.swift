//
//  SitePageView.swift
//  chinese_artwork
//
//  說明頁：關於、聯繫、隱私與條款共用。
//

import SwiftUI

struct SitePageView: View {
    @Environment(\.palette) private var palette
    let page: SitePage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(page.title)
                        .font(.brush(.black, size: 30, relativeTo: .largeTitle))
                        .tracking(0.9)
                        .foregroundStyle(palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    paragraph(page.lead)
                }
                Divider().overlay(palette.hairline)
                ForEach(page.sections, id: \.heading) { section in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(section.heading)
                            .font(.brush(size: 20, relativeTo: .title3))
                            .foregroundStyle(palette.ink)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(section.paragraphs, id: \.self) { paragraph($0) }
                        ForEach(section.links, id: \.url) { link in
                            if link.opensFeedback {
                                NavigationLink(value: Route.feedback) { label(link.label) }
                                    .buttonStyle(.plain)
                            } else {
                                Link(destination: link.url) { label(link.label) }
                            }
                        }
                    }
                }
            }
            .textSelection(.enabled)
            .frame(maxWidth: 720, alignment: .leading)
            .frame(maxWidth: .infinity)
            .pageWidth()
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .navigationTitle(page.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func label(_ text: String) -> some View {
        Text("\(text) →")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(palette.seal)
            .frame(minHeight: Layout.tapTarget)
            .contentShape(.rect)
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(.body)
            .lineSpacing(8)
            .foregroundStyle(palette.ink2)
    }
}
