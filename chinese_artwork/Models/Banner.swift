//
//  Banner.swift
//  chinese_artwork
//
//  首頁輪播；按鈕連往對應的最新消息。
//

import Foundation

struct Banner: Decodable, Identifiable, Hashable {
    let id: Int
    let newsID: Int
    let title: String
    let subtitle: String?
    let description: String?
    let imagePath: String?
    let buttonText: String?

    private enum CodingKeys: String, CodingKey {
        case id, title, subtitle, description, buttonText
        case newsID = "newsId"
        case imagePath = "imageUrl"
    }

    var imageURL: URL? { APIClient.imageURL(imagePath) }
}
