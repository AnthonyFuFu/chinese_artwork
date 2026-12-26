//
//  ImageEncoder.swift
//  chinese_artwork
//
//  把選取的照片縮小成要上傳的頭像與印章。
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum ImageEncoder {
    private static let avatarSide = 512
    private static let sealSide = 600

    /// 頭像：置中裁成正方形的 JPEG。
    static func avatar(_ data: Data) -> APIClient.Body? {
        // 先縮到四倍，短邊仍夠大，長寬比極端的照片才不會糊掉
        guard let image = thumbnail(data, maxSide: avatarSide * 4),
              let context = CGContext(
                data: nil, width: avatarSide, height: avatarSide, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              )
        else { return nil }

        let canvas = CGRect(x: 0, y: 0, width: avatarSide, height: avatarSide)
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)) // 透明圖片的底色
        context.fill(canvas)

        let scale = CGFloat(avatarSide) / CGFloat(min(image.width, image.height))
        let size = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(
            x: (canvas.width - size.width) / 2, y: (canvas.height - size.height) / 2,
            width: size.width, height: size.height
        ))
        return context.makeImage().flatMap { encode($0, as: .jpeg) }
    }

    /// 印章：保留比例與透明背景的 PNG。
    static func seal(_ data: Data) -> APIClient.Body? {
        thumbnail(data, maxSide: sealSide).flatMap { encode($0, as: .png) }
    }

    /// 縮小並套用照片的旋轉方向；無法讀取時回傳 nil。
    private static func thumbnail(_ data: Data, maxSide: Int) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxSide,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private static func encode(_ image: CGImage, as type: UTType) -> APIClient.Body? {
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, type.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.88] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return .image(output as Data, type: type == .png ? "image/png" : "image/jpeg")
    }
}
