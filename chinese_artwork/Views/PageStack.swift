//
//  PageStack.swift
//  chinese_artwork
//
//  每個分頁的外框：導覽列（品牌與帳號選單）與可推入的頁面。
//

import SwiftUI

struct PageStack<Content: View>: View {
    @ViewBuilder let content: Content

    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            content
                .environment(\.openRoute) { path.append($0) }
                .toolbar {
                    ToolbarItem(placement: .navigation) { BrandTitle() }
                    ToolbarItem(placement: .primaryAction) { AccountMenu(path: $path) }
                }
                .navigationDestination(for: Route.self) { route in
                    destination(for: route)
                        .background { PaperBackground() }
                }
                #if os(iOS)
                .toolbarTitleDisplayMode(.inline)
                #endif
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .article(let article, let collection):
            ArticleView(article: article, collection: collection)
        case .sitePage(let page):
            SitePageView(page: page)
        case .resident(let id):
            ResidentArtistView(id: id)
        case .messages:
            MessagesView()
        case .chat(let target):
            ChatView(target: target)
        case .profile:
            ProfileView()
        case .logIn:
            ProfileView(closesAfterLogIn: true)
        case .settings:
            SettingsView()
        case .feedback:
            FeedbackView()
        }
    }
}

extension EnvironmentValues {
    /// 在目前的分頁推入一頁；給不在導覽堆疊裡的面板使用。
    @Entry var openRoute: (Route) -> Void = { _ in }
}

extension View {
    /// 分頁首頁的宣紙背景。
    func pageChrome() -> some View {
        background { PaperBackground() }
    }
}

private struct AccountMenu: View {
    @Environment(AccountStore.self) private var account
    @Environment(ChatStore.self) private var chat
    @Binding var path: [Route]

    var body: some View {
        Menu {
            Section(account.member?.email ?? "尚未登入") {
                if account.member == nil {
                    Button("登入或註冊", systemImage: "person.crop.circle") { path.append(.profile) }
                } else {
                    Button("個人資料與印章", systemImage: "pencil") { path.append(.profile) }
                }
                Button(chat.unread > 0 ? "訊息（\(chat.unread) 則未讀）" : "訊息", systemImage: "bubble.left.and.bubble.right") { path.append(.messages) }
                Button("設定", systemImage: "gearshape") { path.append(.settings) }
                Button("意見回報", systemImage: "envelope") { path.append(.feedback) }
            }
            if account.member != nil {
                Button("登出", systemImage: "rectangle.portrait.and.arrow.right", role: .destructive) { account.logOut() }
            }
        } label: {
            AvatarView(member: account.member, size: 32)
                .overlay(alignment: .topTrailing) { UnreadBadge(count: chat.unread).accessibilityHidden(true) }
        }
        .accessibilityLabel("帳號選單：\(account.member?.name ?? "尚未登入")" + (chat.unread > 0 ? "，\(chat.unread) 則未讀" : ""))
    }
}
