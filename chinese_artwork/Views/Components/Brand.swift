//
//  Brand.swift
//  chinese_artwork
//
//  品牌元素：朱砂印與名稱。
//

import SwiftUI

/// 「藝」字印章。
struct SealMark: View {
    @Environment(\.palette) private var palette
    var size: CGFloat = 32

    var body: some View {
        Text("藝")
            .font(.brushFixed(size: size * 0.55))
            .foregroundStyle(palette.onSeal)
            .frame(width: size, height: size)
            .background(palette.sealGradient, in: .rect(cornerRadius: size * 0.3, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// 導覽列上的印章與名稱。
struct BrandMark: View {
    @Environment(\.palette) private var palette

    var body: some View {
        HStack(spacing: 8) {
            SealMark(size: 28)
            Text("藝術殿堂")
                .font(.brushFixed(size: 17))
                .tracking(0.7)
                .foregroundStyle(palette.ink)
        }
        .fixedSize()
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}
