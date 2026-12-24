//
//  ThemeStore.swift
//  chinese_artwork
//
//  目前的色調，記在這台裝置。
//

import Foundation
import Observation

@Observable
final class ThemeStore {
    private static let key = "theme"

    var tone: Tone {
        didSet { UserDefaults.standard.set(tone.rawValue, forKey: Self.key) }
    }

    init() {
        tone = UserDefaults.standard.string(forKey: Self.key).flatMap(Tone.init) ?? .light
    }
}
