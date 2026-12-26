//
//  Registration.swift
//  chinese_artwork
//
//  註冊表單與等待驗證的帳號。
//

import Foundation

enum Gender: String, Codable, Identifiable {
    /// 還沒選。
    case unset = ""
    case male = "m"
    case female = "f"

    static let choices = [Gender.male, .female]

    var id: Self { self }
    var label: String { self == .male ? "男" : "女" }
}

/// 除了地址都是必填；xxxError 是欄位填錯時的說明，正確時為 nil。
struct Registration: Encodable, Equatable {
    var account = ""
    var password = ""
    var name = ""
    var gender = Gender.unset
    var phone = ""
    var email = ""
    /// 送給後端時是 yyyy-MM-dd，見 cleaned。
    var birthday = ""
    var address = ""

    var accountError: String? {
        account.trimmed.wholeMatch(of: #/[A-Za-z0-9_.]{4,30}/#) == nil ? "4 到 30 個英文、數字、底線或小數點" : nil
    }

    var passwordError: String? { password.count < 8 ? "至少 8 個字" : nil }

    var nameError: String? {
        if name.trimmed.isEmpty { return "請輸入姓名" }
        return name.trimmed.unicodeScalars.count > 45 ? "最多 45 個字" : nil
    }

    var genderError: String? { gender == .unset ? "請選擇性別" : nil }

    var birthdayError: String? { Self.isoDate(birthday) == nil ? "請輸入正確的生日" : nil }

    var phoneError: String? {
        phone.trimmed.wholeMatch(of: #/\+?[0-9][0-9() \-]{6,17}[0-9]/#) == nil ? "請輸入正確的電話" : nil
    }

    var emailError: String? {
        let email = email.trimmed
        return email.count > 50 || email.wholeMatch(of: #/[^\s@]+@[^\s@]+/#) == nil ? "請輸入有效的電子郵件" : nil
    }

    var addressError: String? { address.trimmed.count > 100 ? "最多 100 個字" : nil }

    var isValid: Bool {
        [accountError, passwordError, nameError, genderError, birthdayError, phoneError, emailError, addressError].allSatisfy { $0 == nil }
    }

    /// 送出前去掉頭尾空白並整理生日。
    var cleaned: Registration {
        Registration(
            account: account.trimmed, password: password, name: name.trimmed, gender: gender, phone: phone.trimmed,
            email: email.trimmed, birthday: Self.isoDate(birthday) ?? "", address: address.trimmed
        )
    }

    /// 把 19900520 或 1990/5/20 換成 1990-05-20；不是存在的日期、還沒到或超過 120 年時為 nil。
    static func isoDate(_ text: String, today: Date = .now) -> String? {
        let parts: [Int]
        if let match = text.trimmed.wholeMatch(of: #/([0-9]{4})([0-9]{2})([0-9]{2})/#) {
            parts = [match.1, match.2, match.3].compactMap { Int($0) }
        } else if let match = text.trimmed.wholeMatch(of: #/([0-9]{4})[\-/. ]([0-9]{1,2})[\-/. ]([0-9]{1,2})/#) {
            parts = [match.1, match.2, match.3].compactMap { Int($0) }
        } else {
            return nil
        }
        let calendar = Calendar(identifier: .gregorian)
        let components = DateComponents(calendar: calendar, year: parts[0], month: parts[1], day: parts[2])
        guard components.isValidDate, let date = components.date,
              let oldest = calendar.date(byAdding: .year, value: -120, to: today), date >= oldest, date <= today
        else { return nil }
        return String(format: "%04d-%02d-%02d", parts[0], parts[1], parts[2])
    }
}

/// 已經註冊、還沒驗證信箱的帳號。
struct PendingAccount: Equatable {
    let account: String
    let password: String
    let email: String
}

/// Google 確認過、還沒註冊的人；ticket 與 verifier 要在註冊時交回後端。
struct GoogleUser: Equatable {
    let ticket: String
    let verifier: String
    let email: String
    let name: String
}

/// 目前開放的註冊方式。
struct AccountOptions: Decodable {
    let email: Bool
    let google: Bool
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
