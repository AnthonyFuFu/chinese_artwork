//
//  SearchView.swift
//  chinese_artwork
//
//  搜尋藝術品或藝術家。
//

import SwiftUI

struct SearchView: View {
    @Environment(\.palette) private var palette
    @Environment(ContentStore.self) private var content

    @State private var text = ""

    private let examples = ["蘇軾", "北宋", "故宮"]

    var body: some View {
        let search = SiteSearch(text)
        let artists = search.artists(in: content.artists.value ?? [])
        let artworks = search.artworks(in: content.artworks.value ?? [])

        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if search.terms.isEmpty {
                    prompt
                } else {
                    // 載入完成後不佔空間；其中一份失敗時，另一份的結果仍可使用
                    LoadStateView(remote: content.artists)
                    LoadStateView(remote: content.artworks)

                    if !artists.isEmpty {
                        SectionHead(eyebrow: "ARTISTS", title: "藝術家 \(artists.count) 位")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 280), spacing: 16)], spacing: 16) {
                            ForEach(artists) { ArtistCard(artist: $0) }
                        }
                        .padding(.bottom, 40)
                    }
                    if !artworks.isEmpty {
                        SectionHead(eyebrow: "COLLECTION", title: "作品 \(artworks.count) 件")
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 16)], spacing: 16) {
                            ForEach(artworks) { ArtworkCard(artwork: $0) }
                        }
                    }
                    if artists.isEmpty, artworks.isEmpty, content.artists.value != nil, content.artworks.value != nil {
                        Text("沒有符合的藝術家或作品，換個關鍵字試試。")
                            .font(.subheadline)
                            .foregroundStyle(palette.ink2)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 64)
                    }
                }
            }
            .pageWidth()
            .padding(.top, 16)
            .padding(.bottom, 88) // 讓出客服按鈕
        }
        .dismissesKeyboardOnScroll()
        .searchable(text: $text, prompt: "搜尋藝術品或藝術家")
    }

    private var prompt: some View {
        VStack(spacing: 8) {
            Text("想找什麼？")
                .font(.brush(size: 22, relativeTo: .title2))
                .foregroundStyle(palette.ink)
            Text("輸入姓名、作品、朝代或典藏地，多個關鍵字以空白分隔")
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .multilineTextAlignment(.center)
            // 放大字級時排不下，改成直排
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) { exampleButtons }
                VStack(spacing: 10) { exampleButtons }
            }
            .padding(.top, 16)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 88)
    }

    private var exampleButtons: some View {
        ForEach(examples, id: \.self) { example in
            Button(example) { text = example }
                .buttonStyle(SealButtonStyle())
        }
    }
}
