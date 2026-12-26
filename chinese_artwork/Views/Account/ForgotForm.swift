//
//  ForgotForm.swift
//  chinese_artwork
//
//  會員忘記密碼：先寄驗證碼到信箱，再設定新密碼並登入。
//

import SwiftUI

struct ForgotForm: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var store
    let onLogin: () -> Void
    let onSent: (String) -> Void

    @State private var email = ""
    @State private var isBusy = false
    @State private var problem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            LabeledField(label: "電子郵件") {
                TextField("電子郵件", text: $email, prompt: Text(verbatim: ""))
                    .submitLabel(.go)
                    .onSubmit(submit)
                    .autocorrectionDisabled()
                    #if !os(macOS)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
            }
            if let problem { ProblemText(text: problem) }
            Button(action: submit) {
                Text(isBusy ? "處理中…" : "寄出驗證碼").frame(maxWidth: .infinity)
            }
            .buttonStyle(SealButtonStyle())
            Text("藝術家的帳號請找管理者重設密碼。")
                .font(.caption)
                .foregroundStyle(palette.ink3)
                .frame(maxWidth: .infinity)
            FormLink(text: "回到登入", action: onLogin)
        }
        .disabled(isBusy)
        .padding(24)
        .card()
        .frame(maxWidth: 480)
    }

    private func submit() {
        guard !isBusy else { return }
        let form = Registration(email: email).cleaned
        problem = form.emailError
        guard problem == nil else { return }
        isBusy = true
        Task {
            problem = await store.forgotPassword(email: form.email)
            isBusy = false
            if problem == nil { onSent(form.email) }
        }
    }
}

struct ResetForm: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var store
    let email: String
    let onChangeEmail: () -> Void

    @State private var code = ""
    @State private var password = ""
    @State private var again = ""
    /// 按過送出後才顯示欄位錯誤。
    @State private var showsErrors = false
    @State private var isBusy = false
    @State private var isResent = false
    @State private var problem: String?

    private var trimmedCode: String { code.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var codeError: String? { trimmedCode.wholeMatch(of: #/[0-9]{6}/#) == nil ? "請輸入信裡的六位數字" : nil }
    private var passwordError: String? { Registration(password: password).passwordError }
    private var againError: String? { again == password ? nil : "兩次輸入的密碼不一樣" }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(email)
                .font(.body.weight(.semibold))
                .foregroundStyle(palette.ink)
            fields
            if let problem { ProblemText(text: problem) }
            if isResent {
                Text("已經重新寄出，請看最新的一封")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.seal)
            }
            Button(action: submit) {
                Text(isBusy ? "處理中…" : "設定新密碼並登入").frame(maxWidth: .infinity)
            }
            .buttonStyle(SealButtonStyle())
            VStack(spacing: 0) {
                FormLink(text: "重新寄送") {
                    run {
                        let reason = await store.forgotPassword(email: email)
                        isResent = reason == nil
                        return reason
                    }
                }
                FormLink(text: "換一個信箱", action: onChangeEmail)
            }
        }
        .disabled(isBusy)
        .padding(24)
        .card()
        .frame(maxWidth: 480)
    }

    @ViewBuilder
    private var fields: some View {
        LabeledField(label: "六位數驗證碼", error: showsErrors ? codeError : nil) {
            TextField("六位數驗證碼", text: $code, prompt: Text(verbatim: ""))
                .autocorrectionDisabled()
                #if !os(macOS)
                .textContentType(.oneTimeCode)
                .keyboardType(.numberPad)
                #endif
        }
        LabeledField(label: "新密碼", error: showsErrors ? passwordError : nil) {
            SecureField("新密碼", text: $password, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.newPassword)
                #endif
        }
        LabeledField(label: "再輸入一次新密碼", error: showsErrors ? againError : nil) {
            SecureField("再輸入一次新密碼", text: $again, prompt: Text(verbatim: ""))
                .submitLabel(.go)
                .onSubmit(submit)
                #if !os(macOS)
                .textContentType(.newPassword)
                #endif
        }
    }

    private func submit() {
        showsErrors = codeError != nil || passwordError != nil || againError != nil
        guard !showsErrors else {
            problem = nil
            isResent = false
            return
        }
        run { await store.resetPassword(email: email, code: trimmedCode, password: password) }
    }

    /// work 回傳失敗的原因。
    private func run(_ work: @escaping () async -> String?) {
        guard !isBusy else { return }
        isBusy = true
        problem = nil
        isResent = false
        Task {
            problem = await work()
            isBusy = false
        }
    }
}
