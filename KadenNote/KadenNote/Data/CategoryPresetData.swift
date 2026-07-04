import Foundation
import SwiftData

/// MVP初期搭載の9カテゴリのプリセット値。仕様書「カテゴリプリセット一覧」に基づく一般的な傾向値。
/// 年1回程度の見直しを想定し、値の変更はこの配列を編集するだけで反映される。
enum CategoryPresetData {
    static let all: [ApplianceCategory] = [
        ApplianceCategory(
            name: "エアコン",
            sfSymbolName: "wind",
            sortOrder: 0,
            avgLifespanYears: 10, // 標準使用期間(部品保有目安)。実際の平均使用年数は14年。
            modelChangeMonths: [2, 3, 8, 9, 10],
            saleMonths: [3, 9],
            consumableTemplates: [
                ConsumableTemplate(type: .filter, label: "フィルター清掃", cycleDays: 14),
            ]
        ),
        ApplianceCategory(
            name: "冷蔵庫",
            sfSymbolName: "refrigerator",
            sortOrder: 1,
            avgLifespanYears: 13.5,
            modelChangeMonths: [8, 9],
            saleMonths: [3, 9],
            consumableTemplates: []
        ),
        ApplianceCategory(
            name: "洗濯機（縦型）",
            sfSymbolName: "washer",
            sortOrder: 2,
            avgLifespanYears: 10,
            modelChangeMonths: [4, 5],
            saleMonths: [6, 12],
            consumableTemplates: []
        ),
        ApplianceCategory(
            name: "テレビ",
            sfSymbolName: "tv",
            sortOrder: 3,
            avgLifespanYears: 10.5,
            modelChangeMonths: [7, 8, 9],
            saleMonths: [12, 1],
            consumableTemplates: []
        ),
        ApplianceCategory(
            name: "掃除機",
            sfSymbolName: "trash.circle",
            sortOrder: 4,
            avgLifespanYears: 7, // サイクロン式7年/紙パック式10年/コードレス5〜7年の目安値
            modelChangeMonths: [9, 10, 11],
            saleMonths: [12, 1],
            consumableTemplates: [
                ConsumableTemplate(type: .filter, label: "フィルター清掃", cycleDays: 60),
            ]
        ),
        ApplianceCategory(
            name: "空気清浄機",
            sfSymbolName: "aqi.medium",
            sortOrder: 5,
            avgLifespanYears: 10,
            modelChangeMonths: [7, 8],
            saleMonths: [12, 1],
            consumableTemplates: [
                ConsumableTemplate(type: .filter, label: "プレフィルター清掃", cycleDays: 14),
                ConsumableTemplate(type: .filter, label: "脱臭フィルター交換", cycleDays: 548),
                ConsumableTemplate(type: .filter, label: "集塵フィルター交換", cycleDays: 3650),
            ]
        ),
        ApplianceCategory(
            name: "浄水器",
            sfSymbolName: "drop.fill",
            sortOrder: 6,
            avgLifespanYears: nil,
            modelChangeMonths: [],
            saleMonths: [],
            consumableTemplates: [
                // デフォルトは蛇口直結型の目安。ポット型・据え置き型はユーザーが個別に上書きする。
                ConsumableTemplate(type: .filter, label: "カートリッジ交換", cycleDays: 90),
            ]
        ),
        ApplianceCategory(
            name: "火災警報器（電池式）",
            sfSymbolName: "flame.fill",
            sortOrder: 7,
            avgLifespanYears: 10, // 本体交換10年(法定)
            modelChangeMonths: [],
            saleMonths: [],
            consumableTemplates: [
                ConsumableTemplate(type: .battery, label: "電池交換", cycleDays: 365),
            ]
        ),
        ApplianceCategory(
            name: "リモコン（電池）",
            sfSymbolName: "wave.3.right",
            sortOrder: 8,
            avgLifespanYears: nil,
            modelChangeMonths: [],
            saleMonths: [],
            consumableTemplates: [
                ConsumableTemplate(type: .battery, label: "電池交換", cycleDays: 365),
            ]
        ),
    ]

    /// 初回起動時、ApplianceCategoryが1件も存在しなければプリセットを投入する。
    @MainActor
    static func seedIfNeeded(context: ModelContext) {
        let descriptor = FetchDescriptor<ApplianceCategory>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        for category in all {
            context.insert(category)
        }
        try? context.save()
    }
}
