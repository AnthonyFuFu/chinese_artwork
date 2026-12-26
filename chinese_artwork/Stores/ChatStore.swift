//
//  ChatStore.swift
//  chinese_artwork
//
//  會員與駐站藝術家的對話清單、未讀數，以及正在看的對話。
//

import Foundation
import Observation

@Observable
final class ChatStore {
    /// 自己的對話，最近的在前；還沒載入時為 nil。
    private(set) var rooms: [ChatRoom]?
    /// 對話清單載入失敗的原因。
    private(set) var failure: String?

    @ObservationIgnored private let account: AccountStore
    @ObservationIgnored private var owner: Member.ID?

    init(account: AccountStore) {
        self.account = account
    }

    var unread: Int { (rooms ?? []).reduce(0) { $0 + $1.unread } }

    /// 登入期間定時更新，直到取消。
    func watch() async {
        if owner != account.member?.id { // 換了帳號，不能留著前一個人的對話
            owner = account.member?.id
            rooms = nil
            failure = nil
        }
        while owner != nil, !Task.isCancelled {
            await refresh()
            try? await Task.sleep(for: .seconds(20))
        }
    }

    func refresh() async {
        guard let id = owner else { return }
        do {
            let loaded: [ChatRoom] = try await account.request("GET", "chat/rooms")
            guard owner == id else { return }
            rooms = loaded
            failure = nil
        } catch {
            if owner == id, !Task.isCancelled { failure = reason(for: error) }
        }
    }

    /// 取得訊息，同時標示為已讀。
    func messages(in room: ChatRoom.ID, _ range: Conversation.Range) async throws -> [ChatMessage] {
        let query = switch range {
        case .latest: ""
        case .after(let id): "?after=\(id)"
        case .before(let id): "?before=\(id)"
        }
        let messages: [ChatMessage] = try await account.request("GET", "chat/rooms/\(room)/messages\(query)")
        if let index = rooms?.firstIndex(where: { $0.id == room && $0.unread > 0 }) { rooms?[index].unread = 0 }
        return messages
    }

    func reply(_ text: String, in room: ChatRoom.ID) async throws -> Sent {
        try await post("chat/rooms/\(room)/messages", Outgoing(text: text, artworkId: nil))
    }

    /// 傳訊息給駐站藝術家；第一次會建立對話。
    func contact(_ artist: ResidentArtist.ID, _ text: String, about work: ResidentWork.ID?) async throws -> Sent {
        try await post("chat/artists/\(artist)/messages", Outgoing(text: text, artworkId: work))
    }

    private func post(_ path: String, _ message: Outgoing) async throws -> Sent {
        try await account.request("POST", path, body: .json(JSONEncoder().encode(message)))
    }

    private struct Outgoing: Encodable {
        let text: String
        let artworkId: Int?
    }

    struct Sent: Decodable {
        let roomId: Int
        let message: ChatMessage
    }
}

/// 正在看的對話。
@Observable
final class Conversation {
    enum Range {
        case latest
        case after(ChatMessage.ID)
        case before(ChatMessage.ID)
    }

    /// 後端一次最多回傳的訊息數。
    static let pageSize = 100

    /// 由舊到新；還沒載入時為 nil。
    private(set) var messages: [ChatMessage]?
    private(set) var hasEarlier = false
    private(set) var failure: String?

    @ObservationIgnored private let fetch: (Range) async throws -> [ChatMessage]

    init(_ fetch: @escaping (Range) async throws -> [ChatMessage]) {
        self.fetch = fetch
    }

    func update() async {
        do {
            if let last = messages?.last {
                add(try await fetch(.after(last.id)))
            } else {
                let loaded = try await fetch(.latest)
                hasEarlier = loaded.count == Self.pageSize
                add(loaded)
            }
            failure = nil
        } catch {
            // 已經有內容時，下次再試就好
            if messages == nil, !Task.isCancelled { failure = reason(for: error) }
        }
    }

    func loadEarlier() async {
        guard let first = messages?.first else { return }
        hasEarlier = false
        do {
            let loaded = try await fetch(.before(first.id))
            add(loaded)
            hasEarlier = loaded.count == Self.pageSize
        } catch {
            hasEarlier = true
        }
    }

    /// 定時更新和送出可能拿到同一則，以編號去除重複。
    func add(_ added: [ChatMessage]) {
        let known = Set((messages ?? []).map(\.id))
        let all = (messages ?? []) + added.filter { !known.contains($0.id) }
        messages = all.sorted { $0.id < $1.id }
    }
}
