//
//  Chat.swift
//  chinese_artwork
//
//  會員與駐站藝術家的對話。
//

import Foundation

/// 一段對話；name 與 avatarUrl 是對方的。
struct ChatRoom: Decodable, Identifiable, Hashable {
    let id: Int
    let artistId: Int
    let name: String
    let avatarUrl: String?
    let lastText: String
    /// 毫秒時間戳，lastTime 與訊息的 time 相同。
    let lastTime: Double
    var unread: Int
}

struct ChatMessage: Decodable, Identifiable, Hashable {
    let id: Int
    let text: String
    let time: Double
    let isMine: Bool
    /// 詢問的作品名稱。
    let artwork: String?
}

/// 要開啟的對話：既有的對話，或從藝術家頁過來、還不知道有沒有對話。
struct ChatTarget: Hashable {
    var roomID: ChatRoom.ID?
    var artistID: ResidentArtist.ID?
    /// 要詢問的作品。
    var workID: ResidentWork.ID?
}

/// 今天的訊息只顯示時間，其他加上日期。
func chatTime(_ time: Double, now: Date = .now, calendar: Calendar = .current) -> String {
    let date = Date(timeIntervalSince1970: time / 1000)
    let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
    guard let year = parts.year, let month = parts.month, let day = parts.day, let hour = parts.hour, let minute = parts.minute else { return "" }
    let clock = "\(hour):\(minute < 10 ? "0" : "")\(minute)"
    if calendar.isDate(date, inSameDayAs: now) { return clock }
    let isThisYear = calendar.component(.year, from: now) == year
    return "\(isThisYear ? "" : "\(year)/")\(month)/\(day) \(clock)"
}
