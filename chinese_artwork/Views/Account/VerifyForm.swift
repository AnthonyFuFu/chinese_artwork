//
//  VerifyForm.swift
//  chinese_artwork
//
//  輸入信箱收到的驗證碼；成功後帳號開通並登入。
//

import SwiftUI

struct VerifyForm: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var store
    let email: String

    @State private var code = ""
    @State private var isBusy = false
    @State private var isResent = false
    @State private var problem: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(email)
                .font(.body.weight(.semibold))
                .foregroundStyle(palette.ink)
            LabeledField(label: "六位數驗證碼") {
                TextField("六位數驗證碼", text: $code, prompt: Text(verbatim: ""))
                    .onSubmit(submit)
                    .autocorrectionDisabled()
                    #if !os(macOS)
                    .textContentType(.oneTimeCode)
                    .keyboardType(.numberPad)
                    #endif
            }
            if let problem { ProblemText(text: problem) }
            if isResent {
                Text("已經重新寄出，請看最新的一封")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.seal)
            }
            Button(action: submit) {
                Text(isBusy ? "處理中…" : "開通帳號").frame(maxWidth: .infinity)
            }
            .buttonStyle(SealButtonStyle())
            VStack(spacing: 0) {
                FormLink(text: "重新寄送") {
                    run {
                        let reason = await store.resendCode()
                        isResent = reason == nil
                        return reason
                    }
                }
                FormLink(text: "返回") { store.pending = nil }
            }
        }
        .disabled(isBusy)
        .padding(24)
        .card()
        .frame(maxWidth: 480)
    }

    private func submit() {
        let code = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard code.wholeMatch(of: #/[0-9]{6}/#) != nil else {
            problem = "請輸入信裡的六位數字"
            isResent = false
            return
        }
        run { await store.verify(code: code) }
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
