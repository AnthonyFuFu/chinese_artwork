//
//  GoogleButton.swift
//  chinese_artwork
//
//  用系統的登入視窗打開 Google；顏色依 Google 的品牌規範，不隨色調改變。
//

import AuthenticationServices
import SwiftUI

struct GoogleButton: View {
    @Environment(AccountStore.self) private var store
    @Environment(\.webAuthenticationSession) private var browser
    @Binding var problem: String?

    @State private var isBusy = false

    var body: some View {
        Button(action: signIn) {
            HStack(spacing: 10) {
                Image("GoogleMark").resizable().frame(width: 20, height: 20)
                    .accessibilityHidden(true)
                Text(isBusy ? "正在確認 Google 帳號…" : "使用 Google 帳戶繼續")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color(red: 0.12, green: 0.12, blue: 0.12))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: Layout.tapTarget)
            .background(.white, in: .capsule)
            .overlay { Capsule().strokeBorder(Color(red: 0.45, green: 0.47, blue: 0.46)) }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }

    private func signIn() {
        let proof = GoogleProof()
        guard let url = AccountStore.googleURL(challenge: proof.challenge) else { return }
        isBusy = true
        problem = nil
        Task {
            do {
                let callback = try await browser.authenticate(using: url, callbackURLScheme: AccountStore.googleScheme)
                problem = await store.finishGoogle(callback, verifier: proof.verifier)
            } catch ASWebAuthenticationSessionError.canceledLogin {
                problem = AccountStore.googleCancelled
            } catch {
                problem = AccountStore.googleFailed
            }
            isBusy = false
        }
    }
}
