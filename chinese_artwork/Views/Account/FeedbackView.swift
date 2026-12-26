//
//  FeedbackView.swift
//  chinese_artwork
//
//  寄給管理員的意見回報；不用登入。和藝術家聯絡請用訊息。
//

import SwiftUI

struct FeedbackView: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var account

    @State private var kind = FeedbackKind.problem
    @State private var content = ""
    /// 還沒改過時為 nil，登入的人先帶入信箱。
    @State private var typedEmail: String?
    @State private var isBusy = false
    @State private var isSent = false
    @State private var problem: String?

    private static let maxLength = 2000

    private var email: String { typedEmail ?? account.member?.email ?? "" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(title: "意見回報", description: "寫給 App 的管理員。想聯絡藝術家，請到「藝術家」分頁傳訊息。")
                VStack(alignment: .leading, spacing: 16) {
                    if isSent { thanks } else { form }
                }
                .padding(24)
                .card()
                .frame(maxWidth: 480)
            }
            .pageWidth()
            .padding(.bottom, 40)
        }
        .dismissesKeyboardOnScroll()
        .navigationTitle("意見回報")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    @ViewBuilder
    private var thanks: some View {
        Text("已經送出，謝謝你")
            .font(.brush(size: 20, relativeTo: .title3))
            .foregroundStyle(palette.ink)
        Text("管理員會在後台看到。有留電子郵件的話，需要時會回信給你。")
            .font(.subheadline)
            .foregroundStyle(palette.ink2)
        Button("再寫一則") { isSent = false }
            .buttonStyle(SealButtonStyle())
    }

    @ViewBuilder
    private var form: some View {
        LabeledField(label: "類型") {
            Picker("類型", selection: $kind) {
                ForEach(FeedbackKind.allCases) { Text($0.label).tag($0) }
            }
            .pickerStyle(.menu)
        }
        LabeledField(label: "內容", note: "在哪一頁、做了什麼、看到什麼結果") {
            TextField("內容", text: $content, prompt: Text(verbatim: ""), axis: .vertical)
                .lineLimit(5...12)
                .padding(.vertical, 12)
        }
        LabeledField(label: "電子郵件（選填）", note: "想收到回覆時填寫") {
            TextField("電子郵件", text: Binding { email } set: { typedEmail = $0 }, prompt: Text(verbatim: ""))
                .autocorrectionDisabled()
                #if !os(macOS)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                #endif
        }
        if let problem { ProblemText(text: problem) }
        Button { Task { await send() } } label: {
            Text(isBusy ? "傳送中…" : "送出").frame(maxWidth: .infinity)
        }
        .buttonStyle(SealButtonStyle())
        .disabled(isBusy)
    }

    private func send() async {
        let text = content.trimmingCharacters(in: .whitespacesAndNewlines)
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            problem = "請寫下內容"
        } else if text.count > Self.maxLength {
            problem = "內容最多 \(Self.maxLength) 個字"
        } else if !address.isEmpty, Registration(email: address).emailError != nil {
            problem = "請輸入有效的電子郵件，或留空"
        } else {
            problem = nil
        }
        guard problem == nil, !isBusy else { return }
        isBusy = true
        problem = await account.sendFeedback(kind, content: text, email: address)
        isBusy = false
        if problem == nil {
            content = ""
            isSent = true
        }
    }
}
