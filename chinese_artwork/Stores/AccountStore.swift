//
//  AccountStore.swift
//  chinese_artwork
//
//  登入中的帳號（存在後端），以及集字格預設值（存在這台裝置）。
//

import Foundation
import Observation

@Observable
final class AccountStore {
    private static let gridKey = "gridDefaults"

    /// 會員或藝術家；沒有登入時為 nil。
    private(set) var member: Member?
    /// 還在確認上次的登入是否有效。
    private(set) var isRestoring: Bool
    @ObservationIgnored private var token: String?

    /// 進入字典時集字格的初始設定。
    var gridDefaults: GridSettings {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(gridDefaults), forKey: Self.gridKey) }
    }

    init() {
        UserDefaults.standard.removeObject(forKey: "member") // 登入功能推出前的示範資料
        gridDefaults = UserDefaults.standard.data(forKey: Self.gridKey)
            .flatMap { try? JSONDecoder().decode(GridSettings.self, from: $0) } ?? GridSettings()
        let token = SessionKeychain.read()
        self.token = token
        isRestoring = token != nil
    }

    /// 確認上次的登入；連不上時保留 Token，下次再試。
    func restore() async {
        guard token != nil, member == nil else { return }
        isRestoring = true
        _ = await send("GET", "account")
        isRestoring = false
    }

    // MARK: - 以下都回傳失敗的原因，成功時為 nil

    func logIn(account: String, password: String) async -> String? {
        await reasonOfFailure {
            let body = try JSONEncoder().encode(["account": account, "password": password])
            let session: Session = try await APIClient.send("POST", "account/login", body: .json(body))
            keep(session.token)
            member = session.profile
        }
    }

    func save(name: String, email: String) async -> String? {
        guard let body = try? JSONEncoder().encode(["name": name, "email": email]) else { return Self.unknownReason }
        return await send("PUT", "account", body: .json(body))
    }

    func upload(_ image: APIClient.Body, to slot: ImageSlot) async -> String? {
        await send("PUT", "account/images/\(slot.path)", body: image)
    }

    func removeImage(_ slot: ImageSlot) async -> String? {
        await send("DELETE", "account/images/\(slot.path)")
    }

    func logOut() {
        keep(nil)
        member = nil
    }

    // MARK: - 連線

    private struct Session: Decodable {
        let token: String
        let profile: Member
    }

    private static let unknownReason = "發生問題，請稍後再試"

    private func send(_ method: String, _ path: String, body: APIClient.Body? = nil) async -> String? {
        let sent = token
        return await reasonOfFailure {
            do {
                let profile: Member = try await APIClient.send(method, path, token: sent, body: body)
                if token == sent { member = profile } // 等待期間可能已經登出
            } catch let error as APIError {
                if error.status == 401, token == sent { logOut() } // 過期，或在別處換過密碼
                throw error
            }
        }
    }

    private func reasonOfFailure(_ work: () async throws -> Void) async -> String? {
        do {
            try await work()
            return nil
        } catch let error as APIError {
            return error.reason ?? Self.unknownReason
        } catch is URLError {
            return "連不上伺服器，請稍後再試"
        } catch {
            return Self.unknownReason
        }
    }

    private func keep(_ token: String?) {
        self.token = token
        SessionKeychain.write(token)
    }
}

/// 帳號可以上傳的圖片。
enum ImageSlot: Equatable {
    case avatar
    case seal(SealKind)

    /// 後端 API 的名稱。
    var path: String {
        switch self {
        case .avatar: "avatar"
        case .seal(let kind): kind.rawValue
        }
    }
}
