//
//  SessionKeychain.swift
//  chinese_artwork
//
//  登入的 Token 存在鑰匙圈，不進備份。
//

import Foundation
import Security

enum SessionKeychain {
    private static let item: [CFString: Any] = [
        kSecClass: kSecClassGenericPassword,
        kSecAttrService: "chinese-artwork.session",
    ]

    static func read() -> String? {
        let query = item.merging([kSecReturnData: true]) { $1 }
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// nil 為刪除。
    static func write(_ token: String?) {
        SecItemDelete(item as CFDictionary)
        guard let token else { return }
        let attributes = item.merging([
            kSecValueData: Data(token.utf8),
            kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]) { $1 }
        SecItemAdd(attributes as CFDictionary, nil)
    }
}
