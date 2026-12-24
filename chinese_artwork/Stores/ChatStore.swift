//
//  ChatStore.swift
//  chinese_artwork
//
//  客服對話；目前為模擬回覆，之後改接後端。
//

import Foundation
import Observation

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

@Observable
final class ChatStore {
    let agentName = "小助手"

    private(set) var messages = [ChatMessage(text: "您好！有什麼我可以幫助您的嗎？", isUser: false)]

    func send(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        messages.append(ChatMessage(text: text, isUser: true))
        Task {
            try? await Task.sleep(for: .seconds(1))
            messages.append(ChatMessage(text: "您剛才說: \"\(text)\"，我會盡快回覆您。", isUser: false))
        }
    }
}
