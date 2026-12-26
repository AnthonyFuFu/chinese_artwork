//
//  ProfileView.swift
//  chinese_artwork
//
//  沒有登入時是登入、註冊與忘記密碼；登入後可以編輯個人資料、頭像與印章。
//

import PhotosUI
import SwiftUI

struct ProfileView: View {
    @Environment(AccountStore.self) private var account
    @Environment(\.dismiss) private var dismiss
    var closesAfterLogIn = false

    @State private var isRegistering = false
    @State private var isForgetting = false
    /// 重設密碼的驗證碼寄到的信箱；還沒寄時為 nil。
    @State private var resetEmail: String?

    private enum Step { case editor, restoring, verify, register, reset, forgot, login }

    private var step: Step {
        if account.member != nil { return .editor }
        if account.isRestoring { return .restoring }
        if account.pending != nil { return .verify }
        if isRegistering || account.googleUser != nil { return .register }
        if resetEmail != nil { return .reset }
        return isForgetting ? .forgot : .login
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let member = account.member {
                    PageTitle(title: "個人資料", description: "頭像會出現在右上角，印章會蓋在集字格上。")
                    ProfileEditor(member: member)
                        .id(member.account)
                } else if account.isRestoring {
                    LoadingView()
                } else if let pending = account.pending {
                    PageTitle(title: "驗證信箱", description: "驗證碼已經寄到你的信箱，15 分鐘內有效。沒看到的話，請找找垃圾郵件。")
                    VerifyForm(email: pending.email)
                } else if step == .register {
                    PageTitle(title: "註冊", description: account.googleUser == nil
                        ? "註冊後可以使用自己的頭像，並把印章蓋在集字格上。"
                        : "再填幾項資料就完成了，信箱已經由 Google 確認。")
                    RegisterForm(google: account.googleUser) {
                        isRegistering = false
                    } onUseEmail: {
                        isRegistering = true
                        account.googleUser = nil
                    }
                        .id(account.googleUser?.ticket)
                } else if let resetEmail {
                    PageTitle(title: "忘記密碼", description: "輸入信裡的驗證碼，再設定新的密碼。15 分鐘內有效，沒看到信的話，請找找垃圾郵件。")
                    ResetForm(email: resetEmail) { self.resetEmail = nil }
                } else if isForgetting {
                    PageTitle(title: "忘記密碼", description: "輸入註冊時的電子郵件，我們會寄驗證碼給你。")
                    ForgotForm { isForgetting = false } onSent: { resetEmail = $0 }
                } else {
                    PageTitle(title: "登入", description: "登入後可以使用自己的頭像，並把印章蓋在集字格上。")
                    LoginForm { isRegistering = true } onForgot: { isForgetting = true }
                }
            }
            .pageWidth()
            .padding(.bottom, 40)
        }
        .id(step) // 換表單時從頭看起
        .dismissesKeyboardOnScroll()
        .onChange(of: account.member == nil) { // 重設後會直接登入，下次登出時從登入頁開始
            isForgetting = false
            resetEmail = nil
            if closesAfterLogIn, account.member != nil { dismiss() }
        }
        .task {
            await account.restore() // 開啟 App 時連不上，進來時再試一次
            if account.member == nil { await account.loadOptions() }
        }
    }
}

private struct ProfileEditor: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var account
    let member: Member

    @State private var name: String
    @State private var email: String
    /// 按過儲存後才顯示欄位錯誤，剛打開時不會滿江紅。
    @State private var showsErrors = false
    @State private var isSaving = false
    @State private var isSaved = false
    @State private var problem: String?

    /// 正在上傳或移除的圖片。
    @State private var busySlot: ImageSlot?
    @State private var imageProblem: (slot: ImageSlot, text: String)?

    init(member: Member) {
        self.member = member
        _name = State(initialValue: member.name)
        _email = State(initialValue: member.email)
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 28) {
                avatar
                fields
            }
            .padding(24)
            Divider().overlay(palette.hairline)
            seals.padding(24)
        }
        .card()
        .frame(maxWidth: 640)
        .onChange(of: [name, email]) { isSaved = false }
    }

    // MARK: - 圖片

    private var avatar: some View {
        VStack(spacing: 8) {
            AvatarView(member: member, size: 132)
            PhotoButton(label: "更換頭像", onPick: { upload($0, to: .avatar) }) {
                Text("更換頭像")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.ink)
                    .padding(.horizontal, 18)
                    .frame(minHeight: Layout.tapTarget)
                    .background(palette.surfaceSunken, in: .capsule)
                    .contentShape(.capsule)
            }
            .padding(.top, 8)
            if member.avatarUrl != nil {
                textButton("移除圖片") { remove(.avatar) }
            }
            if let imageProblem, imageProblem.slot == .avatar { ProblemText(text: imageProblem.text) }
        }
        .frame(maxWidth: .infinity)
        .opacity(busySlot == .avatar ? 0.5 : 1)
        .disabled(busySlot != nil)
    }

    private var seals: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("印章")
                .font(.brush(size: 20, relativeTo: .title3))
                .foregroundStyle(palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text("選好圖片就會儲存。請把圖片裁到只剩印章，白底或透明底都可以。")
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 124), spacing: 12, alignment: .top)], spacing: 20) {
                ForEach(SealKind.allCases) { kind in seal(kind) }
            }
            .padding(.top, 16)
            if let imageProblem, imageProblem.slot != .avatar {
                ProblemText(text: imageProblem.text).padding(.top, 8)
            }
        }
        .disabled(busySlot != nil)
    }

    private func seal(_ kind: SealKind) -> some View {
        let path = member.seals[kind]
        let action = path == nil ? "上傳" : "更換"
        let shape = RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
        return VStack(spacing: 2) {
            Group {
                if let path { FittedSeal(url: APIClient.imageURL(path)) } else { Color.clear }
            }
            .padding(10)
            .frame(width: 104, height: 104)
            .background(Pigment.sheet, in: shape)
            .overlay { shape.strokeBorder(palette.hairline) }
            .accessibilityHidden(true)

            Text(kind.label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink)
                .padding(.top, 8)
            Text(kind.hint)
                .font(.caption)
                .foregroundStyle(palette.ink3)
                .multilineTextAlignment(.center)
            // 字級放大時排不下，改成直排
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) { sealButtons(kind, action: action, canRemove: path != nil) }
                VStack(spacing: 0) { sealButtons(kind, action: action, canRemove: path != nil) }
            }
        }
        .frame(maxWidth: .infinity)
        .opacity(busySlot == .seal(kind) ? 0.5 : 1)
    }

    @ViewBuilder
    private func sealButtons(_ kind: SealKind, action: String, canRemove: Bool) -> some View {
        PhotoButton(label: action + kind.label, onPick: { upload($0, to: .seal(kind)) }) {
            Text(action)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.seal)
                .fixedSize()
                .padding(.horizontal, 10)
                .frame(minHeight: Layout.tapTarget)
                .contentShape(.rect)
        }
        if canRemove {
            textButton("移除") { remove(.seal(kind)) }
                .accessibilityLabel("移除\(kind.label)")
        }
    }

    private func upload(_ photo: PhotosPickerItem, to slot: ImageSlot) {
        change(slot) {
            guard let data = try? await photo.loadTransferable(type: Data.self),
                  let image = slot == .avatar ? ImageEncoder.avatar(data) : ImageEncoder.seal(data)
            else { return "無法讀取這張圖片，請換一張試試。" }
            return await account.upload(image, to: slot)
        }
    }

    private func remove(_ slot: ImageSlot) {
        change(slot) { await account.removeImage(slot) }
    }

    /// work 回傳失敗的原因。
    private func change(_ slot: ImageSlot, work: @escaping () async -> String?) {
        busySlot = slot
        imageProblem = nil
        Task {
            if let reason = await work() { imageProblem = (slot, reason) }
            busySlot = nil
        }
    }

    // MARK: - 欄位

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var nameError: String? {
        if trimmedName.isEmpty { return "請輸入姓名" }
        return trimmedName.count > 45 ? "最多 45 個字" : nil
    }

    private var emailError: String? {
        email.wholeMatch(of: #/[^\s@]+@[^\s@]+/#) == nil ? "請輸入有效的電子郵件" : nil
    }

    private var isChanged: Bool { name != member.name || email != member.email }

    private var fields: some View {
        VStack(alignment: .leading, spacing: 16) {
            LabeledField(label: "帳號", note: member.kind.label) {
                Text(member.account).foregroundStyle(palette.ink2)
            }
            LabeledField(label: "姓名", error: showsErrors ? nameError : nil, note: member.canRename ? nil : "貢獻以姓名統計，要改名請找管理者") {
                if member.canRename {
                    TextField("姓名", text: $name, prompt: Text(verbatim: ""))
                        #if !os(macOS)
                        .textContentType(.name)
                        #endif
                } else {
                    Text(name).foregroundStyle(palette.ink2)
                }
            }
            LabeledField(label: "電子郵件", error: showsErrors ? emailError : nil) {
                TextField("電子郵件", text: $email, prompt: Text(verbatim: ""))
                    .autocorrectionDisabled()
                    #if !os(macOS)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
            }
            if let problem { ProblemText(text: problem) }
            HStack(spacing: 8) {
                Button("儲存", action: save)
                    .buttonStyle(SealButtonStyle(padding: 26))
                    .disabled(isSaving)
                textButton("取消變更") {
                    name = member.name
                    email = member.email
                    showsErrors = false
                    problem = nil
                }
                .disabled(!isChanged)
                .opacity(isChanged ? 1 : 0.45)
                if isSaved {
                    Label("已儲存", systemImage: "checkmark")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.seal)
                }
            }
        }
    }

    private func save() {
        showsErrors = nameError != nil || emailError != nil
        guard !showsErrors else { return }
        isSaving = true
        problem = nil
        name = trimmedName
        Task {
            problem = await account.save(name: name, email: email)
            isSaved = problem == nil
            isSaving = false
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(palette.ink3)
                .fixedSize()
                .padding(.horizontal, 10)
                .frame(minHeight: Layout.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

/// 點一下從相簿選一張圖片。
private struct PhotoButton<Content: View>: View {
    let label: String
    let onPick: (PhotosPickerItem) -> Void
    @ViewBuilder let content: Content

    @State private var picked: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $picked, matching: .images) { content }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .onChange(of: picked) {
                guard let photo = picked else { return }
                picked = nil // 允許再次選擇同一張
                onPick(photo)
            }
    }
}
