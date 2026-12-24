//
//  ChatView.swift
//  chinese_artwork
//
//  右下角的客服按鈕與對話視窗。
//

import SwiftUI

struct ChatButton: View {
    @Environment(\.palette) private var palette
    @State private var isPresented = false

    var body: some View {
        Button { isPresented = true } label: {
            Image(systemName: "ellipsis.message.fill")
                .font(.system(size: 21))
                .foregroundStyle(palette.onSeal)
                .frame(width: 50, height: 50)
                .background(palette.seal, in: .circle)
                .shadow(color: palette.shadow.opacity(0.2), radius: 8, y: 4)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .padding(.trailing, 16)
        .padding(.bottom, 15)
        .accessibilityLabel("開啟客服對話")
        .sheet(isPresented: $isPresented) {
            ChatView()
                .presentationDetents([.medium, .large])
                #if os(macOS)
                .frame(width: 360, height: 480)
                #endif
        }
    }
}

private struct ChatView: View {
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss
    @Environment(ChatStore.self) private var chat
    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            Text("服務員 \(chat.agentName)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.onSeal)
                .frame(maxWidth: .infinity, minHeight: 52)
                .overlay(alignment: .trailing) {
                    Button("關閉", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.plain)
                        .foregroundStyle(palette.onSeal)
                        .frame(width: 52, height: 52)
                        .contentShape(.rect)
                }
                .background(palette.seal)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(chat.messages) { bubble($0) }
                }
                .padding(16)
            }
            .defaultScrollAnchor(.top, for: .alignment)
            .defaultScrollAnchor(.bottom, for: .sizeChanges)

            HStack(spacing: 10) {
                TextField("輸入訊息", text: $draft)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .frame(minHeight: Layout.tapTarget)
                    .overlay { Capsule().strokeBorder(palette.hairlineStrong) }
                    .onSubmit(send)
                Button("送出", action: send)
                    .buttonStyle(SealButtonStyle())
            }
            .padding(12)
        }
        .foregroundStyle(palette.ink)
        .background(palette.surface)
    }

    private func bubble(_ message: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 10) {
            if message.isUser {
                Spacer(minLength: 60)
            } else {
                Text(chat.agentName.prefix(1))
                    .font(.brushFixed(size: 18))
                    .foregroundStyle(palette.seal)
                    .frame(width: 38, height: 38)
                    .background(palette.surfaceSunken, in: .circle)
                    .accessibilityHidden(true)
            }
            Text(message.text)
                .font(.subheadline)
                .foregroundStyle(message.isUser ? palette.onSeal : palette.ink)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    message.isUser ? palette.seal : palette.surfaceSunken,
                    in: .rect(cornerRadius: 14, style: .continuous)
                )
            if !message.isUser { Spacer(minLength: 40) }
        }
    }

    private func send() {
        chat.send(draft)
        draft = ""
    }
}
