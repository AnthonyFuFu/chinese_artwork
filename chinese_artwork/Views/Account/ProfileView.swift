//
//  ProfileView.swift
//  chinese_artwork
//
//  個人資料：頭像、顯示名稱、姓名與電子郵件。
//

import PhotosUI
import SwiftUI

struct ProfileView: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var account

    private struct Message {
        let text: String
        var isError = false
    }

    @State private var draft = Member()
    @State private var pickedPhoto: PhotosPickerItem?
    /// 按過儲存後才顯示欄位錯誤，剛打開時不會滿江紅。
    @State private var showsErrors = false
    @State private var message: Message?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(title: "個人資料", description: "顯示名稱與頭像會出現在右上角的帳號選單。")
                VStack(spacing: 28) {
                    avatar
                    fields
                }
                .padding(24)
                .card()
                .frame(maxWidth: 560)
            }
            .pageWidth()
            .padding(.bottom, 40)
        }
        .dismissesKeyboardOnScroll()
        .onAppear { draft = account.member }
        .onChange(of: draft) { message = nil }
        .onChange(of: pickedPhoto) { loadPhoto() }
    }

    // MARK: - 頭像

    private var avatar: some View {
        VStack(spacing: 8) {
            AvatarView(member: draft, size: 132)
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Text("更換頭像")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 18)
                    .frame(minHeight: Layout.tapTarget)
                    .background(palette.surfaceSunken, in: .capsule)
                    .contentShape(.capsule)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
            if draft.avatar != nil {
                textButton("移除圖片") { draft.avatar = nil }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func loadPhoto() {
        guard let item = pickedPhoto else { return }
        pickedPhoto = nil // 允許再次選擇同一張
        Task {
            if let data = try? await item.loadTransferable(type: Data.self), let avatar = AvatarEncoder.encode(data) {
                draft.avatar = avatar
            } else {
                message = Message(text: "無法讀取這張圖片，請換一張試試。", isError: true)
            }
        }
    }

    // MARK: - 欄位

    private var displayNameError: String? {
        let name = draft.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty { return "請輸入顯示名稱" }
        return name.count > 20 ? "最多 20 個字" : nil
    }

    private var fullNameError: String? {
        draft.fullName.trimmingCharacters(in: .whitespacesAndNewlines).count > 40 ? "最多 40 個字" : nil
    }

    private var emailError: String? {
        draft.email.wholeMatch(of: #/[^\s@]+@[^\s@]+/#) == nil ? "請輸入有效的電子郵件" : nil
    }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 8) {
            field("顯示名稱", text: $draft.displayName, error: displayNameError)
            field("姓名", text: $draft.fullName, error: fullNameError)
                #if !os(macOS)
                .textContentType(.name)
                #endif
            field("電子郵件", text: $draft.email, error: emailError)
                .autocorrectionDisabled()
                #if !os(macOS)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                #endif

            HStack(spacing: 8) {
                Button("儲存", action: save)
                    .buttonStyle(SealButtonStyle(padding: 26))
                textButton("取消變更") {
                    draft = account.member
                    showsErrors = false
                }
                .disabled(draft == account.member)
                .opacity(draft == account.member ? 0.45 : 1)
                if let message {
                    HStack(spacing: 4) {
                        if !message.isError { Image(systemName: "checkmark") }
                        Text(message.text)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(message.isError ? palette.danger : palette.seal)
                }
            }
        }
    }

    private func field(_ label: String, text: Binding<String>, error: String?) -> some View {
        let error = showsErrors ? error : nil
        return VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink2)
                .accessibilityHidden(true)
            TextField(label, text: text, prompt: Text(verbatim: ""))
                .textFieldStyle(.plain)
                .labelsHidden()
                .padding(.horizontal, 14)
                .frame(minHeight: 46)
                .background(palette.surfaceSunken, in: .rect(cornerRadius: Radius.sm, style: .continuous))
                .overlay {
                    if error != nil {
                        RoundedRectangle(cornerRadius: Radius.sm, style: .continuous).strokeBorder(palette.danger)
                    }
                }
            Text(error ?? " ")
                .font(.caption)
                .foregroundStyle(palette.danger)
                .accessibilityHidden(error == nil)
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .padding(.horizontal, 10)
                .frame(minHeight: Layout.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    private func save() {
        guard displayNameError == nil, fullNameError == nil, emailError == nil else {
            showsErrors = true
            return
        }
        showsErrors = false
        var member = draft
        member.displayName = member.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        member.fullName = member.fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        account.member = member
        draft = member
        // draft 的 onChange 會清掉訊息，等它跑完再顯示
        Task { message = Message(text: "已儲存") }
    }
}
