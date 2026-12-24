//
//  APIClient.swift
//  chinese_artwork
//
//  後端 ChineseArtwork 的 Web API。
//

import Foundation

enum APIClient {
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

    /// 後端回傳的圖片路徑（/upload/...，可能含中文與空白）補上網域。
    static func imageURL(_ path: String?) -> URL? {
        guard let path, let encoded = path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else { return nil }
        return URL(string: baseURL + encoded)
    }
}
