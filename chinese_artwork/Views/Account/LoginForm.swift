//
//  LoginForm.swift
//  chinese_artwork
//
//  會員與藝術家的登入表單。
//

import SwiftUI

struct LoginForm: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var store

    let onRegister: () -> Void
    let onForgot: () -> Void

    private enum Focus { case account, password }

    @State private var account = ""
    @State private var password = ""
    @State private var isBusy = false
    @State private var problem: String?
    @FocusState private var focus: Focus?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            LabeledField(label: "帳號") {
                TextField("帳號", text: $account, prompt: Text(verbatim: ""))
                    .focused($focus, equals: .account)
                    .submitLabel(.next)
                    .onSubmit { focus = .password }
                    .autocorrectionDisabled()
                    #if !os(macOS)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    #endif
            }
            LabeledField(label: "密碼") {
                SecureField("密碼", text: $password, prompt: Text(verbatim: ""))
                    .focused($focus, equals: .password)
                    .submitLabel(.go)
                    .onSubmit(submit)
                    #if !os(macOS)
                    .textContentType(.password)
                    #endif
            }
            if let problem { ProblemText(text: problem) }
            Button(action: submit) {
                Text(isBusy ? "登入中…" : "登入").frame(maxWidth: .infinity)
            }
            .buttonStyle(SealButtonStyle())
            .disabled(isBusy)
            .padding(.top, 4)
            if store.options?.google == true { GoogleButton(problem: $problem) }
            VStack(spacing: 0) {
                FormLink(text: "還沒有帳號？註冊", action: onRegister)
                if store.options?.email == true { FormLink(text: "忘記密碼？", action: onForgot) }
            }
        }
        .padding(24)
        .card()
        .frame(maxWidth: 480)
    }

    private func submit() {
        let account = account.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !isBusy else { return }
        guard !account.isEmpty, !password.isEmpty else {
            problem = "請輸入帳號與密碼"
            return
        }
        focus = nil
        isBusy = true
        problem = nil
        Task {
            problem = await store.logIn(account: account, password: password)
            isBusy = false
        }
    }
}

/// 名稱在上、輸入框在下。
struct LabeledField<Field: View>: View {
    @Environment(\.palette) private var palette
    let label: String
    var error: String?
    /// 沒有錯誤時的說明。
    var note: String?
    @ViewBuilder let field: Field

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink2)
                .accessibilityHidden(true)
            field
                .textFieldStyle(.plain)
                .labelsHidden()
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .background(palette.surfaceSunken, in: .rect(cornerRadius: Radius.sm, style: .continuous))
                .overlay {
                    if error != nil {
                        RoundedRectangle(cornerRadius: Radius.sm, style: .continuous).strokeBorder(palette.danger)
                    }
                }
            if let text = error ?? note {
                Text(text)
                    .font(.caption)
                    .foregroundStyle(error == nil ? palette.ink3 : palette.danger)
            }
        }
    }
}

struct ProblemText: View {
    @Environment(\.palette) private var palette
    let text: String

    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(palette.danger)
    }
}

/// 表單最下面置中的文字按鈕。
struct FormLink: View {
    @Environment(\.palette) private var palette
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(palette.seal)
                .frame(maxWidth: .infinity, minHeight: Layout.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
