//
//  GoogleProof.swift
//  chinese_artwork
//
//  Google 登入的一次性密碼（PKCE）；只有發起登入的這台裝置能用回傳的票券。
//

import CryptoKit
import Foundation

struct GoogleProof {
    /// 留在這台裝置，換取登入時才交給後端。
    let verifier: String
    /// 打開登入頁時附上的雜湊。
    let challenge: String

    init() {
        verifier = SymmetricKey(size: .bits256).withUnsafeBytes { Self.base64URL(Data($0)) }
        challenge = Self.base64URL(Data(SHA256.hash(data: Data(verifier.utf8))))
    }

    private static func base64URL(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
