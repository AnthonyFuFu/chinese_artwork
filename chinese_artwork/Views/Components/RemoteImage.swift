//
//  RemoteImage.swift
//  chinese_artwork
//
//  後端的圖片，填滿所在區域；沒有圖片、載入中或失敗時顯示替代內容。
//

import SwiftUI

struct RemoteImage<Placeholder: View>: View {
    let url: URL?
    @ViewBuilder var placeholder: Placeholder

    var body: some View {
        AsyncImage(url: url) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else {
                placeholder
            }
        }
    }
}
