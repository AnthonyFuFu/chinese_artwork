//
//  AvatarEncoder.swift
//  chinese_artwork
//
//  把選取的照片置中裁成正方形並縮小成 256×256 的 JPEG，避免把原圖存進偏好設定。
//

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum AvatarEncoder {
    private static let side = 256

    /// 無法讀取圖片時回傳 nil。
    static func encode(_ data: Data) -> Data? {
        // 短邊至少要有 256，長寬比極端的照片才不會糊掉；同時套用照片的旋轉方向
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: side * 4,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
              let context = CGContext(
                data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
              )
        else { return nil }

        let canvas = CGRect(x: 0, y: 0, width: side, height: side)
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)) // 透明圖片的底色
        context.fill(canvas)

        let scale = CGFloat(side) / CGFloat(min(image.width, image.height))
        let size = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
        context.interpolationQuality = .high
        context.draw(image, in: CGRect(
            x: (canvas.width - size.width) / 2, y: (canvas.height - size.height) / 2,
            width: size.width, height: size.height
        ))

        let output = NSMutableData()
        guard let result = context.makeImage(),
              let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        CGImageDestinationAddImage(destination, result, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
        return CGImageDestinationFinalize(destination) ? output as Data : nil
    }

    static func decode(_ data: Data) -> CGImage? {
        CGImageSourceCreateWithData(data as CFData, nil).flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) }
    }
}
