//
//  ChatView.swift
//  chinese_artwork
//
//  會員與駐站藝術家的一段對話。
//

import SwiftUI

struct ChatView: View {
    @Environment(AccountStore.self) private var account
    @Environment(ChatStore.self) private var chat
    @Environment(ContentStore.self) private var content
    let target: ChatTarget

    private var title: String {
        chat.rooms?.first { $0.id == target.roomID }?.name
            ?? content.residents.value?.first { $0.id == target.artistID }?.name
            ?? "訊息"
    }

    /// 從藝術家頁過來時，要先知道藝術家的資料與有沒有既有的對話。
    private var isReady: Bool {
        target.roomID != nil || (content.residents.value != nil && chat.rooms != nil)
    }

    var body: some View {
        SignedInContent {
            if target.roomID == nil, account.member?.kind == .artist {
                ChatNotice(text: "請用會員帳號聯絡藝術家。")
            } else if isReady {
                ChatThread(target: target)
            } else if let failure = content.residents.failure ?? chat.failure {
                LoadFailedView(reason: failure) {
                    content.residents.load()
                    Task { await chat.refresh() }
                }
            } else {
                LoadingView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onAppear { if target.roomID == nil { content.residents.load() } }
        .navigationTitle(title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

private struct ChatThread: View {
    @Environment(\.palette) private var palette
    @Environment(ChatStore.self) private var chat
    @Environment(ContentStore.self) private var content
    let target: ChatTarget

    private static let maxLength = 1000

    /// 第一次傳訊息後建立的對話。
    @State private var createdID: ChatRoom.ID?
    @State private var conversation: Conversation?
    @State private var asksWork = true
    /// 還沒改過時為 nil，以詢問作品的句子開頭。
    @State private var edited: String?
    @State private var isSending = false
    @State private var problem: String?

    private var artist: ResidentArtist? {
        content.residents.value?.first { $0.id == target.artistID }
    }

    private var roomID: ChatRoom.ID? {
        target.roomID ?? createdID ?? chat.rooms?.first { $0.artistId == target.artistID }?.id
    }

    private var work: ResidentWork? {
        asksWork ? artist?.works.first { $0.id == target.workID } : nil
    }

    private var draft: String {
        edited ?? work.map { "您好，我想購買〈\($0.title)〉，請問作品還在嗎？" } ?? ""
    }

    private var trimmedDraft: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            messages.frame(maxWidth: .infinity, maxHeight: .infinity)
            if roomID != nil || artist != nil {
                composer
                    .frame(maxWidth: 720)
                    .pageWidth()
                    .padding(.vertical, 10)
            }
        }
        .task(id: roomID) {
            guard let roomID else { return }
            let current = Conversation { try await chat.messages(in: roomID, $0) }
            conversation = current
            while !Task.isCancelled {
                await current.update()
                try? await Task.sleep(for: .seconds(4))
            }
        }
    }

    @ViewBuilder
    private var messages: some View {
        if roomID == nil {
            ScrollView {
                ChatNotice(text: artist.map {
                    "這是你和\($0.name)的第一則訊息。對方會看到你的姓名與頭像，看不到你的電話與電子郵件。"
                } ?? "找不到這位藝術家，可能已經不再公開。")
                .pageWidth()
            }
        } else if let conversation, let loaded = conversation.messages {
            ScrollView {
                VStack(spacing: 12) {
                    if conversation.hasEarlier {
                        FormLink(text: "看更早的訊息") { Task { await conversation.loadEarlier() } }
                    }
                    ForEach(loaded) { MessageBubble(message: $0) }
                }
                .frame(maxWidth: 720)
                .pageWidth()
                .padding(.vertical, 16)
            }
            .defaultScrollAnchor(.bottom) // 打開時與有新訊息時停在最下面
            .dismissesKeyboardOnScroll()
        } else if let conversation, let failure = conversation.failure {
            LoadFailedView(reason: failure) { Task { await conversation.update() } }
                .pageWidth()
        } else {
            LoadingView()
        }
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let work {
                HStack(spacing: 4) {
                    Text("詢問作品〈\(work.title)〉")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.seal)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button("不附上作品", systemImage: "xmark") {
                        edited = draft // 已經打好的字留著
                        asksWork = false
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(palette.ink2)
                    .frame(width: Layout.tapTarget, height: Layout.tapTarget)
                    .contentShape(.rect)
                }
            }
            if let problem { ProblemText(text: problem) }
            HStack(alignment: .bottom, spacing: 10) {
                TextField("輸入訊息", text: Binding { draft } set: { edited = String($0.prefix(Self.maxLength)) }, axis: .vertical)
                    .lineLimit(1...5)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .frame(minHeight: Layout.tapTarget)
                    .background(palette.surface, in: .rect(cornerRadius: 22, style: .continuous))
                    .overlay { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(palette.hairlineStrong) }
                let isDisabled = isSending || trimmedDraft.isEmpty
                Button(isSending ? "傳送中" : "送出") { Task { await send() } }
                    .buttonStyle(SealButtonStyle())
                    .fixedSize()
                    .disabled(isDisabled)
                    .opacity(isDisabled ? 0.5 : 1)
            }
        }
    }

    private func send() async {
        let text = trimmedDraft
        guard !text.isEmpty, !isSending else { return }
        isSending = true
        problem = nil
        defer { isSending = false }
        do {
            let sent: ChatStore.Sent
            if let roomID, work == nil {
                sent = try await chat.reply(text, in: roomID)
            } else if let artist {
                sent = try await chat.contact(artist.id, text, about: work?.id)
            } else {
                return
            }
            conversation?.add([sent.message])
            createdID = sent.roomId
            asksWork = false
            edited = ""
            await chat.refresh()
        } catch {
            problem = reason(for: error)
        }
    }
}

private struct MessageBubble: View {
    @Environment(\.palette) private var palette
    let message: ChatMessage

    var body: some View {
        HStack(spacing: 0) {
            if message.isMine { Spacer(minLength: 48) }
            VStack(alignment: message.isMine ? .trailing : .leading, spacing: 4) {
                VStack(alignment: .leading, spacing: 4) {
                    if let artwork = message.artwork {
                        Text("詢問作品〈\(artwork)〉").font(.caption.weight(.semibold))
                    }
                    Text(message.text)
                        .font(.subheadline)
                        .textSelection(.enabled)
                }
                .foregroundStyle(message.isMine ? palette.onSeal : palette.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(message.isMine ? palette.seal : palette.surface, in: .rect(cornerRadius: 16, style: .continuous))
                Text(chatTime(message.time))
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
                    .padding(.horizontal, 4)
            }
            if !message.isMine { Spacer(minLength: 48) }
        }
    }
}
