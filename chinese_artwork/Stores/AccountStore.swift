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

    /// 等著輸入驗證碼。
    var pending: PendingAccount?
    /// 等著填完註冊資料。
    var googleUser: GoogleUser?
    /// 開放的註冊方式；還沒問到時為 nil。
    private(set) var options: AccountOptions?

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

    /// 看看開放哪些註冊方式；連不上時維持原樣。
    func loadOptions() async {
        if let options: AccountOptions = try? await APIClient.get("account/options") { self.options = options }
    }

    /// 要用瀏覽器打開的 Google 登入網址；登入後回到 googleScheme 開頭的網址。
    static func googleURL(challenge: String) -> URL? {
        URL(string: "\(APIClient.baseURL)/api/account/google/start?client=app&challenge=\(challenge)")
    }

    /// 與後端 GoogleSignIn 約定的網址開頭。
    static let googleScheme = "com.anthonyfu.moshanhe"
    static let googleCancelled = "已經取消 Google 登入"
    static let googleFailed = "Google 登入失敗，請再試一次"

    // MARK: - 以下都回傳失敗的原因，成功時為 nil

    func logIn(account: String, password: String) async -> String? {
        await reasonOfFailure {
            do {
                open(try await post("login", ["account": account, "password": password]))
            } catch let error as APIError {
                guard let email = error.unverifiedEmail else { throw error }
                pending = PendingAccount(account: account, password: password, email: email)
            }
        }
    }

    /// 成功後要輸入信箱收到的驗證碼。
    func register(_ form: Registration) async -> String? {
        await reasonOfFailure {
            let sent: Sent = try await post("register", form)
            pending = PendingAccount(account: form.account, password: form.password, email: sent.email)
        }
    }

    func verify(code: String) async -> String? {
        guard let pending else { return nil }
        return await reasonOfFailure {
            open(try await post("verify", ["account": pending.account, "password": pending.password, "code": code]))
        }
    }

    func resendCode() async -> String? {
        guard let pending else { return nil }
        return await reasonOfFailure {
            let _: Sent = try await post("verify/resend", ["account": pending.account, "password": pending.password])
        }
    }

    /// 忘記密碼：把驗證碼寄到註冊時的信箱。
    func forgotPassword(email: String) async -> String? {
        await reasonOfFailure {
            let _: Sent = try await post("password/forgot", ["email": email])
        }
    }

    /// 驗證碼正確就換成新密碼並登入。
    func resetPassword(email: String, code: String, password: String) async -> String? {
        await reasonOfFailure {
            open(try await post("password/reset", ["email": email, "code": code, "password": password]))
        }
    }

    /// 從 Google 回來：註冊過就登入，否則帶著姓名與信箱去填註冊表單。
    func finishGoogle(_ callback: URL, verifier: String) async -> String? {
        let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
        guard let ticket = items.first(where: { $0.name == "google" })?.value else {
            let isCancelled = items.contains { $0.name == "google_error" && $0.value == "cancelled" }
            return isCancelled ? Self.googleCancelled : Self.googleFailed
        }
        return await reasonOfFailure {
            let result: GoogleResult = try await post("google", ["ticket": ticket, "verifier": verifier])
            if let token = result.token, let profile = result.profile {
                open(Session(token: token, profile: profile))
            } else {
                googleUser = GoogleUser(ticket: ticket, verifier: verifier, email: result.email ?? "", name: result.name ?? "")
            }
        }
    }

    func register(_ form: Registration, google: GoogleUser) async -> String? {
        await reasonOfFailure {
            open(try await post("google/register", GoogleRegistration(
                ticket: google.ticket, verifier: google.verifier, account: form.account, password: form.password,
                name: form.name, gender: form.gender, phone: form.phone, birthday: form.birthday, address: form.address
            )))
        }
    }

    func save(name: String, email: String) async -> String? {
        guard let body = try? JSONEncoder().encode(["name": name, "email": email]) else { return "發生問題，請稍後再試" }
        return await send("PUT", "account", body: .json(body))
    }

    func upload(_ image: APIClient.Body, to slot: ImageSlot) async -> String? {
        await send("PUT", "account/images/\(slot.path)", body: image)
    }

    func removeImage(_ slot: ImageSlot) async -> String? {
        await send("DELETE", "account/images/\(slot.path)")
    }

    /// 寄給管理員的意見回報，不用登入。
    func sendFeedback(_ kind: FeedbackKind, content: String, email: String) async -> String? {
        await reasonOfFailure {
            let feedback = Feedback(type: kind, content: content, email: email, source: "ios")
            let _: Empty = try await request("POST", "feedback", body: .json(JSONEncoder().encode(feedback)))
        }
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

    /// 驗證碼寄到的信箱。
    private struct Sent: Decodable {
        let email: String
    }

    /// 註冊過時有 token 與 profile，否則有 email 與 name。
    private struct GoogleResult: Decodable {
        let token: String?
        let profile: Member?
        let email: String?
        let name: String?
    }

    private struct GoogleRegistration: Encodable {
        let ticket, verifier, account, password, name: String
        let gender: Gender
        let phone, birthday, address: String
    }

    private struct Feedback: Encodable {
        let type: FeedbackKind
        let content, email, source: String
    }

    private struct Empty: Decodable {}

    private func post<Value: Decodable>(_ path: String, _ body: some Encodable) async throws -> Value {
        try await APIClient.send("POST", "account/\(path)", body: .json(JSONEncoder().encode(body)))
    }

    private func open(_ session: Session) {
        keep(session.token)
        member = session.profile
        pending = nil
        googleUser = nil
    }

    private func send(_ method: String, _ path: String, body: APIClient.Body? = nil) async -> String? {
        let sent = token
        return await reasonOfFailure {
            let profile: Member = try await request(method, path, body: body)
            if token == sent { member = profile } // 等待期間可能已經登出
        }
    }

    /// 以目前的登入身分送出請求；登入過期，或在別處換過密碼時會登出。
    func request<Value: Decodable>(_ method: String, _ path: String, body: APIClient.Body? = nil) async throws -> Value {
        let sent = token
        do {
            return try await APIClient.send(method, path, token: sent, body: body)
        } catch let error as APIError {
            if error.status == 401, token == sent { logOut() }
            throw error
        }
    }

    private func reasonOfFailure(_ work: () async throws -> Void) async -> String? {
        do {
            try await work()
            return nil
        } catch {
            return reason(for: error)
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
