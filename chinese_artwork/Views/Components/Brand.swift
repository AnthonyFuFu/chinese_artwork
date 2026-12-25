//
//  Brand.swift
//  chinese_artwork
//
//  品牌元素：標誌與名稱。
//

import SwiftUI

/// 標誌：滿月裡的山與河，顏色隨色調改變。
struct BrandMark: View {
    @Environment(\.palette) private var palette
    var size: CGFloat = 32

    var body: some View {
        Image(.brandMark)
            .resizable()
            .foregroundStyle(palette.seal)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// 導覽列上的標誌與名稱。
struct BrandTitle: View {
    @Environment(\.palette) private var palette

    var body: some View {
        HStack(spacing: 8) {
            BrandMark(size: 30)
            Text("墨山河")
                .font(.brushFixed(size: 17))
                .tracking(0.7)
                .foregroundStyle(palette.ink)
        }
        .fixedSize()
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}
