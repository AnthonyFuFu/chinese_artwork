//
//  AvatarView.swift
//  chinese_artwork
//
//  圓形頭像；沒有圖片時顯示名字首字，沒有登入時顯示人像。
//

import SwiftUI

struct AvatarView: View {
    @Environment(\.palette) private var palette
    /// nil 為尚未登入，顯示人像。
    let name: String?
    let imagePath: String?
    let size: CGFloat

    init(name: String?, imagePath: String?, size: CGFloat = 36) {
        self.name = name
        self.imagePath = imagePath
        self.size = size
    }

    init(member: Member?, size: CGFloat = 36) {
        self.init(name: member?.name, imagePath: member?.avatarUrl, size: size)
    }

    var body: some View {
        Group {
            if let name {
                RemoteImage(url: APIClient.imageURL(imagePath)) {
                    Text(name.prefix(1)).font(.brushFixed(size: size * 0.46))
                }
            } else {
                Image(systemName: "person.fill").font(.system(size: size * 0.46))
            }
        }
        .foregroundStyle(palette.seal)
        .frame(width: size, height: size)
        .background(palette.surface)
        .clipShape(.circle)
        .overlay { Circle().strokeBorder(palette.seal.opacity(0.5), lineWidth: 1.5) }
        .accessibilityHidden(true)
    }
}
