//
//  MessagesView.swift
//  chinese_artwork
//
//  對話清單；沒有登入時引導登入。
//

import SwiftUI

struct MessagesView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AccountStore.self) private var account
    @Environment(ChatStore.self) private var chat
    @Environment(AppRouter.self) private var router

    var body: some View {
        ScrollView {
            SignedInContent {
                if let rooms = chat.rooms {
                    if rooms.isEmpty {
                        empty
                    } else {
                        VStack(spacing: 10) {
                            ForEach(rooms) { room in
                                NavigationLink(value: Route.chat(ChatTarget(roomID: room.id))) { RoomCard(room: room) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                } else if let failure = chat.failure {
                    LoadFailedView(reason: failure) { Task { await chat.refresh() } }
                } else {
                    LoadingView()
                }
            }
            .frame(maxWidth: 720)
            .pageWidth()
            .padding(.vertical, 16)
        }
        .navigationTitle("訊息")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private var empty: some View {
        if account.member?.kind == .artist {
            ChatNotice(text: "還沒有人傳訊息給你。在後台把自己設為公開，會員才能在藝術家頁找到你。")
        } else {
            ChatNotice(text: "還沒有對話。先從駐站藝術家裡找一位吧。") {
                Button("看藝術家") {
                    dismiss()
                    router.showArtists()
                }
                .buttonStyle(SealButtonStyle())
            }
        }
    }
}

/// 登入後才顯示的內容。
struct SignedInContent<Content: View>: View {
    @Environment(AccountStore.self) private var account
    @ViewBuilder let content: Content

    var body: some View {
        if account.member != nil {
            content
        } else if account.isRestoring {
            LoadingView()
        } else {
            ChatNotice(text: "登入後就能和駐站藝術家對話。") {
                NavigationLink(value: Route.logIn) { Text("登入或註冊") }
                    .buttonStyle(SealButtonStyle())
            }
        }
    }
}

/// 置中的說明，下方可以放按鈕。
struct ChatNotice<Action: View>: View {
    @Environment(\.palette) private var palette
    let text: String
    @ViewBuilder var action: Action

    var body: some View {
        VStack(spacing: 16) {
            Text(text)
                .font(.subheadline)
                .foregroundStyle(palette.ink2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
            action
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
        .padding(.vertical, 56)
    }
}

extension ChatNotice where Action == EmptyView {
    init(text: String) {
        self.init(text: text) { EmptyView() }
    }
}

private struct RoomCard: View {
    @Environment(\.palette) private var palette
    let room: ChatRoom

    var body: some View {
        HStack(spacing: 14) {
            AvatarView(name: room.name, imagePath: room.avatarUrl, size: 48)
            VStack(alignment: .leading, spacing: 3) {
                Text(room.name)
                    .font(.brush(size: 18, relativeTo: .headline))
                    .foregroundStyle(palette.ink)
                Text(room.lastText)
                    .font(.subheadline)
                    .foregroundStyle(palette.ink2)
                Text(chatTime(room.lastTime))
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            UnreadBadge(count: room.unread)
        }
        .padding(16)
        .card()
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }
}

/// 未讀數；沒有未讀時不佔空間。
struct UnreadBadge: View {
    @Environment(\.palette) private var palette
    let count: Int

    var body: some View {
        if count > 0 {
            Text(count > 99 ? "99+" : "\(count)")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(palette.onSeal)
                .padding(.horizontal, 5)
                .frame(minWidth: 18, minHeight: 18)
                .background(palette.seal, in: .capsule)
                .accessibilityLabel("\(count) 則未讀")
        }
    }
}
