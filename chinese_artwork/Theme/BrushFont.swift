//
//  BrushFont.swift
//  chinese_artwork
//
//  書法標題字體（Noto Serif TC，與網站相同）。
//  字體檔在 Resources/Fonts，第一次使用時註冊，不需要設定 Info.plist。
//  Bold 收錄 Big5 全部漢字；Medium 與 Black 只收錄常用字，其餘字由系統字體補上。
//

import CoreText
import SwiftUI

enum BrushWeight: String, CaseIterable {
    case medium = "NotoSerifTC-Medium"
    case bold = "NotoSerifTC-Bold"
    case black = "NotoSerifTC-Black"
}

extension Font {
    static func brush(_ weight: BrushWeight = .bold, size: CGFloat, relativeTo style: TextStyle = .body) -> Font {
        _ = brushFontsRegistered
        return .custom(weight.rawValue, size: size, relativeTo: style)
    }

    /// 尺寸固定、不隨系統字級縮放；用在格子或圖形裡的字。
    static func brushFixed(_ weight: BrushWeight = .bold, size: CGFloat) -> Font {
        _ = brushFontsRegistered
        return .custom(weight.rawValue, fixedSize: size)
    }

    private static let brushFontsRegistered: Bool = {
        for weight in BrushWeight.allCases {
            guard let url = Bundle.main.url(forResource: weight.rawValue, withExtension: "ttf") else {
                assertionFailure("找不到字體檔：\(weight.rawValue).ttf")
                continue
            }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return true
    }()
}
