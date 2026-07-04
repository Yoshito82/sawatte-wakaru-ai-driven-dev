import Foundation
import SwiftData

enum ConsumableTaskType: String, Codable, CaseIterable {
    case filter
    case battery
}

/// カテゴリが持つ消耗品・電池交換の雛形。Applianceの初回登録時にConsumableTaskへ複製される。
struct ConsumableTemplate: Codable, Hashable {
    var type: ConsumableTaskType
    var label: String
    var cycleDays: Int
}

@Model
final class ApplianceCategory {
    var id: UUID
    var name: String
    var sfSymbolName: String
    var sortOrder: Int

    /// カテゴリ別の平均使用年数目安。空欄扱いのカテゴリはnil。
    var avgLifespanYears: Double?
    /// 型落ち狙いの時期（1〜12の月）
    var modelChangeMonths: [Int]
    /// セール時期（1〜12の月）
    var saleMonths: [Int]
    var consumableTemplates: [ConsumableTemplate]

    @Relationship(deleteRule: .nullify, inverse: \Appliance.category)
    var appliances: [Appliance]? = []

    init(
        id: UUID = UUID(),
        name: String,
        sfSymbolName: String,
        sortOrder: Int,
        avgLifespanYears: Double?,
        modelChangeMonths: [Int],
        saleMonths: [Int],
        consumableTemplates: [ConsumableTemplate]
    ) {
        self.id = id
        self.name = name
        self.sfSymbolName = sfSymbolName
        self.sortOrder = sortOrder
        self.avgLifespanYears = avgLifespanYears
        self.modelChangeMonths = modelChangeMonths
        self.saleMonths = saleMonths
        self.consumableTemplates = consumableTemplates
    }
}
