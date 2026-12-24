//
//  SampleArtists.swift
//  chinese_artwork
//
//  藝術家資料，與網站內容相同；之後改由 API 提供。
//

import Foundation

extension Artist {
    static let samples: [Artist] = [
        Artist(
            id: "wang-xizhi", name: "王羲之", period: .ancient, era: "東晉・303–361", field: "書法",
            bio: "後世尊為「書聖」，行書飄逸流暢，影響歷代書家至深。",
            works: ["蘭亭集序", "快雪時晴帖"]
        ),
        Artist(
            id: "yan-zhenqing", name: "顏真卿", period: .ancient, era: "唐・709–785", field: "書法",
            bio: "楷書端莊雄渾，自成「顏體」，行草則情感奔放。",
            works: ["祭姪文稿", "多寶塔碑"]
        ),
        Artist(
            id: "fan-kuan", name: "范寬", period: .ancient, era: "北宋・約 950–1032", field: "繪畫",
            bio: "以雨點皴描寫關陝山川，氣勢雄偉，是北宋山水的代表。",
            works: ["谿山行旅圖"]
        ),
        Artist(
            id: "su-shi", name: "蘇軾", period: .ancient, era: "北宋・1037–1101", field: "書法",
            bio: "詩文書畫兼擅，「宋四家」之一，書風豐腴而有意趣。",
            works: ["寒食帖", "赤壁賦"]
        ),
        Artist(
            id: "huang-gongwang", name: "黃公望", period: .ancient, era: "元・1269–1354", field: "繪畫",
            bio: "「元四家」之一，筆墨疏朗簡淡，深刻影響明清山水。",
            works: ["富春山居圖"]
        ),
        Artist(
            id: "wu-changshuo", name: "吳昌碩", period: .modern, era: "清末民初・1844–1927", field: "書畫篆刻",
            bio: "以石鼓文入書、入畫、入印，開創渾厚樸拙的金石畫風。",
            works: ["臨石鼓文"]
        ),
        Artist(
            id: "qi-baishi", name: "齊白石", period: .modern, era: "1864–1957", field: "繪畫篆刻",
            bio: "從木匠到畫壇大家，花鳥蟲魚鮮活自然，尤以畫蝦聞名。",
            works: ["墨蝦", "蛙聲十里出山泉"]
        ),
        Artist(
            id: "yu-youren", name: "于右任", period: .modern, era: "1879–1964", field: "書法",
            bio: "融魏碑於行草，並整理歷代草書，倡導「標準草書」。",
            works: ["標準草書千字文"]
        ),
        Artist(
            id: "chang-dai-chien", name: "張大千", period: .modern, era: "1899–1983", field: "繪畫",
            bio: "曾赴敦煌臨摹壁畫，晚年以潑墨潑彩開拓山水新境。",
            works: ["廬山圖", "長江萬里圖"]
        ),
        Artist(
            id: "liu-kuo-sung", name: "劉國松", period: .contemporary, era: "1932 年生", field: "現代水墨",
            bio: "「五月畫會」成員，以獨創的紙筋技法推動水墨現代化。",
            works: ["地球何許？"]
        ),
        Artist(
            id: "ju-ming", name: "朱銘", period: .contemporary, era: "1938–2023", field: "雕塑",
            bio: "自傳統木雕出發，以大塊面的刀法展現太極的力與靜。",
            works: ["太極系列", "人間系列"]
        ),
        Artist(
            id: "xu-bing", name: "徐冰", period: .contemporary, era: "1955 年生", field: "當代藝術",
            bio: "以數千個自創的「偽漢字」，追問文字與意義的關係。",
            works: ["天書", "英文方塊字書法"]
        ),
    ]
}
