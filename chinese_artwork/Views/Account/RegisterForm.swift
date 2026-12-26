//
//  RegisterForm.swift
//  chinese_artwork
//
//  註冊表單。用 Google 註冊時信箱不能改，填完就開通；用信箱註冊則要再輸入驗證碼。
//

import SwiftUI

struct RegisterForm: View {
    @Environment(\.palette) private var palette
    @Environment(AccountStore.self) private var store
    let google: GoogleUser?
    let onLogin: () -> Void
    let onUseEmail: () -> Void

    @State private var form: Registration
    @State private var again = ""
    /// 按過註冊後才顯示欄位錯誤，剛打開時不會滿江紅。
    @State private var showsErrors = false
    @State private var isBusy = false
    @State private var problem: String?

    init(google: GoogleUser?, onLogin: @escaping () -> Void, onUseEmail: @escaping () -> Void) {
        self.google = google
        self.onLogin = onLogin
        self.onUseEmail = onUseEmail
        _form = State(initialValue: Registration(name: google?.name ?? "", email: google?.email ?? ""))
    }

    private var isClosed: Bool { google == nil && store.options?.email == false }
    private var againError: String? { again == form.password ? nil : "兩次輸入的密碼不一樣" }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if isClosed {
                Text(store.options?.google == true ? "信箱註冊還沒開放，請先使用 Google。" : "註冊還沒開放，請晚點再來。")
                    .font(.subheadline)
                    .foregroundStyle(palette.ink2)
                if let problem { ProblemText(text: problem) }
            } else {
                credentials
                person
                contact
                Text("註冊代表你同意首頁下方的使用條款與隱私政策。")
                    .font(.caption)
                    .foregroundStyle(palette.ink3)
                if let problem { ProblemText(text: problem) }
                Button(action: submit) {
                    Text(isBusy ? "處理中…" : google == nil ? "註冊並寄出驗證碼" : "完成註冊").frame(maxWidth: .infinity)
                }
                .buttonStyle(SealButtonStyle())
            }
            if google == nil {
                if store.options?.google == true { GoogleButton(problem: $problem) }
                FormLink(text: "已經有帳號？登入", action: onLogin)
            } else {
                FormLink(text: "改用信箱註冊", action: onUseEmail)
            }
        }
        .disabled(isBusy)
        .padding(24)
        .card()
        .frame(maxWidth: 480)
    }

    // MARK: - 欄位

    @ViewBuilder
    private var credentials: some View {
        LabeledField(label: "帳號", error: shown(form.accountError)) {
            TextField("帳號", text: $form.account, prompt: Text(verbatim: ""))
                .autocorrectionDisabled()
                #if !os(macOS)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                #endif
        }
        LabeledField(label: "密碼", error: shown(form.passwordError)) {
            SecureField("密碼", text: $form.password, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.newPassword)
                #endif
        }
        LabeledField(label: "再輸入一次密碼", error: shown(againError)) {
            SecureField("再輸入一次密碼", text: $again, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.newPassword)
                #endif
        }
    }

    @ViewBuilder
    private var person: some View {
        LabeledField(label: "姓名", error: shown(form.nameError)) {
            TextField("姓名", text: $form.name, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.name)
                #endif
        }
        VStack(alignment: .leading, spacing: 6) {
            Text("性別")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.ink2)
            SegmentedChoice(options: Gender.choices, label: \.label, selection: $form.gender)
                .accessibilityElement(children: .contain)
                .accessibilityLabel("性別")
            if let error = shown(form.genderError) {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(palette.danger)
            }
        }
        LabeledField(label: "生日", error: shown(form.birthdayError), note: "西元年月日，例如 19900520") {
            TextField("生日", text: $form.birthday, prompt: Text(verbatim: ""))
                .autocorrectionDisabled()
                #if !os(macOS)
                .textContentType(.birthdate)
                .keyboardType(.numbersAndPunctuation)
                #endif
        }
    }

    @ViewBuilder
    private var contact: some View {
        LabeledField(label: "電話", error: shown(form.phoneError)) {
            TextField("電話", text: $form.phone, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
                #endif
        }
        LabeledField(label: "電子郵件", error: shown(form.emailError)) {
            if google == nil {
                TextField("電子郵件", text: $form.email, prompt: Text(verbatim: ""))
                    .autocorrectionDisabled()
                    #if !os(macOS)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    #endif
            } else {
                Text(form.email).foregroundStyle(palette.ink2)
            }
        }
        LabeledField(label: "地址（選填）", error: shown(form.addressError)) {
            TextField("地址（選填）", text: $form.address, prompt: Text(verbatim: ""))
                #if !os(macOS)
                .textContentType(.fullStreetAddress)
                #endif
        }
    }

    private func shown(_ error: String?) -> String? { showsErrors ? error : nil }

    private func submit() {
        guard !isBusy else { return }
        showsErrors = !form.isValid || againError != nil
        problem = showsErrors ? "還有欄位沒填好，請看上面的說明" : nil
        guard !showsErrors else { return }
        isBusy = true
        let form = form.cleaned
        Task {
            if let google {
                problem = await store.register(form, google: google)
            } else {
                problem = await store.register(form)
            }
            isBusy = false
        }
    }
}
