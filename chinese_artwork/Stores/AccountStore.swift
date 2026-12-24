//
//  AccountStore.swift
//  chinese_artwork
//
//  個人資料與集字格預設值，記在這台裝置；之後改由 API 提供。
//

import Foundation
import Observation

@Observable
final class AccountStore {
    private static let memberKey = "member"
    private static let gridKey = "gridDefaults"

    var member: Member {
        didSet { Self.write(member, key: Self.memberKey) }
    }

    /// 進入字典時集字格的初始設定。
    var gridDefaults: GridSettings {
        didSet { Self.write(gridDefaults, key: Self.gridKey) }
    }

    init() {
        member = Self.read(key: Self.memberKey) ?? Member()
        gridDefaults = Self.read(key: Self.gridKey) ?? GridSettings()
    }

    private static func read<T: Decodable>(key: String) -> T? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    private static func write(_ value: some Encodable, key: String) {
        UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
