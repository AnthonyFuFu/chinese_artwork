//
//  AvatarView.swift
//  chinese_artwork
//
//  圓形頭像；沒有圖片時顯示名字首字。
//

import SwiftUI

struct AvatarView: View {
    @Environment(\.palette) private var palette
    let member: Member
    var size: CGFloat = 36

    var body: some View {
        Group {
            if let image = member.avatar.flatMap({ AvatarEncoder.decode($0) }) {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(member.displayName.prefix(1))
                    .font(.brushFixed(size: size * 0.46))
                    .foregroundStyle(palette.seal)
            }
        }
        .frame(width: size, height: size)
        .background(palette.surface)
        .clipShape(.circle)
        .overlay { Circle().strokeBorder(palette.seal.opacity(0.5), lineWidth: 1.5) }
        .accessibilityHidden(true)
    }
}
