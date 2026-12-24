//
//  RadicalRepository.swift
//  chinese_artwork
//
//  載入內建的 radicals.json：康熙 214 部首、Big5 第一級常用字 5,401 字。
//  資料來源：Unicode Unihan Database（kRSUnicode），© Unicode, Inc.，Unicode License v3。
//

import Foundation

enum RadicalRepository {
    /// 依筆畫分組的部首；資料本身已按康熙部首順序排列。
    static let strokeGroups: [RadicalStrokeGroup] = Dictionary(grouping: radicals, by: \.strokes)
        .map { RadicalStrokeGroup(strokes: $0.key, radicals: $0.value) }
        .sorted { $0.strokes < $1.strokes }

    static let radicals: [Radical] = {
        // 檔案隨 App 打包，讀不到代表打包有誤，應在開發時就發現
        guard let url = Bundle.main.url(forResource: "radicals", withExtension: "json") else {
            fatalError("找不到 radicals.json")
        }
        do {
            return try JSONDecoder().decode([Radical].self, from: Data(contentsOf: url))
        } catch {
            fatalError("radicals.json 解析失敗：\(error)")
        }
    }()

    /// 反查一個字的部首。
    static func radical(containing character: String) -> Radical? {
        radicals.first { $0.contains(character) }
    }
}
