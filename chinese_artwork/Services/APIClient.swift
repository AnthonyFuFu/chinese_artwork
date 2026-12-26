//
//  APIClient.swift
//  chinese_artwork
//
//  後端 ChineseArtwork 的 Web API。
//

import Foundation

/// 後端回應失敗；reason 是可以給使用者看的原因。
struct APIError: Error {
    let status: Int
    let reason: String?
    /// 帳號密碼正確、但還沒驗證的信箱。
    var unverifiedEmail: String?
}

enum APIClient {
    enum Body {
        case json(Data)
        /// 要上傳的 PNG 或 JPEG。
        case image(Data, type: String)
    }

    static let baseURL = "https://chinese-artwork.anthonyfu.duckdns.org"

    /// 以 GET 取得 JSON；連不上、狀態碼不是 2xx 或格式不符時丟出錯誤。
    static func get<Value: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> Value {
        guard var components = URLComponents(string: "\(baseURL)/api/\(path)") else { throw URLError(.badURL) }
        if !query.isEmpty { components.queryItems = query }
        guard let url = components.url else { throw URLError(.badURL) }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let status = (response as? HTTPURLResponse)?.statusCode, (200..<300).contains(status) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(Value.self, from: data)
    }

    /// 帶著登入的 Token 送出請求；失敗時丟出 APIError 或連線錯誤。
    static func send<Value: Decodable>(_ method: String, _ path: String, token: String? = nil, body: Body? = nil) async throws -> Value {
        guard let url = URL(string: "\(baseURL)/api/\(path)") else { throw URLError(.badURL) }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData)
        request.httpMethod = method
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        switch body {
        case .json(let data):
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = data
        case .image(let data, let type):
            let boundary = UUID().uuidString
            let fileExtension = type == "image/png" ? "png" : "jpg" // 後端會檢查副檔名
            let head = "--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"image.\(fileExtension)\"\r\nContent-Type: \(type)\r\n\r\n"
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            request.httpBody = Data(head.utf8) + data + Data("\r\n--\(boundary)--\r\n".utf8)
        case nil: break
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            let problem = try? JSONDecoder().decode(Problem.self, from: data)
            throw APIError(status: status, reason: problem?.message, unverifiedEmail: problem?.needsVerification == true ? problem?.email : nil)
        }
        return try JSONDecoder().decode(Value.self, from: data)
    }

    private struct Problem: Decodable {
        let message: String?
        let needsVerification: Bool?
        let email: String?
    }

    /// 後端回傳的圖片路徑（/upload/...，可能含中文與空白）補上網域。
    static func imageURL(_ path: String?) -> URL? {
        guard let path, let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
        return URL(string: baseURL + encoded)
    }
}
