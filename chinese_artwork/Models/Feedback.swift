//
//  Feedback.swift
//  chinese_artwork
//
//  意見回報的類型；原始值是後端 API 的名稱。
//

import Foundation

enum FeedbackKind: String, Encodable, CaseIterable, Identifiable {
    case problem, suggestion, account, other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .problem: "功能壞了或內容有誤"
        case .suggestion: "建議"
        case .account: "帳號問題"
        case .other: "其他"
        }
    }
}
