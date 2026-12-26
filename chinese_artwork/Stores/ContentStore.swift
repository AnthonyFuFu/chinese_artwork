//
//  ContentStore.swift
//  chinese_artwork
//
//  從後端載入的內容，各頁共用；每一份只載入一次，失敗可重試。
//

import Foundation
import Observation

/// 一份後端資料與它的載入狀態。
@Observable
final class Remote<Value> {
    private(set) var value: Value?
    /// 載入失敗的原因。
    private(set) var failure: String?

    @ObservationIgnored private var isLoading = false
    @ObservationIgnored private let fetch: () async throws -> Value

    init(_ fetch: @escaping () async throws -> Value) {
        self.fetch = fetch
    }

    /// 尚未載入時才會連線；不隨畫面消失而取消，切換分頁不會中斷。
    func load() {
        guard value == nil, !isLoading else { return }
        isLoading = true
        failure = nil
        Task {
            do {
                value = try await fetch()
            } catch {
                failure = reason(for: error)
            }
            isLoading = false
        }
    }
}

@Observable
final class ContentStore {
    let articles = Remote<[Article]> { try await APIClient.get("news") }
    let banners = Remote<[Banner]> { try await APIClient.get("news/banners") }
    let artists = Remote<[Artist]> { try await APIClient.get("famousArtist") }
    /// 可以傳訊息、購買作品的藝術家。
    let residents = Remote<[ResidentArtist]> { try await APIClient.get("resident-artist") }
    let artworks = Remote<[Artwork]> { try await APIClient.get("famousArtwork") }
    let dynasties = Remote<[Dynasty]> { try await APIClient.get("poetry") }
    /// 春聯、橫批與四字吉語。
    let couplets = Remote<[Couplet]> { try await APIClient.get("couplet") }
    /// 月份、季節、節氣與每一天的雅稱，已依時間排好。
    let aliases = Remote<[AliasGroup]> { try await APIClient.get("month-alias") }
    /// 字典收錄的書體。
    let scriptStyles = Remote<[String]> { try await APIClient.get("dictionary/styles") }
    let radicals = Remote<RadicalIndex> { RadicalIndex(radicals: try await APIClient.get("dictionary/radicals")) }

    /// 有作品的分類，順序依作品出現的先後。
    var artworkCategories: [ArtworkCategory] {
        (artworks.value ?? []).map(\.category).reduce(into: []) { result, category in
            if !result.contains(category) { result.append(category) }
        }
    }
}
