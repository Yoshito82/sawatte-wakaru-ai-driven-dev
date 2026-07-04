import Foundation
import SwiftData

enum ReplacementReasonTag: String, Codable, CaseIterable {
    case lifespan
    case modelChange
    case sale
    case distribute
}

/// Phase 3で生成される買い替え提案。Phase 1ではモデル定義のみで、生成ロジックは未実装。
@Model
final class ReplacementSuggestion {
    var id: UUID
    var suggestedYear: Int
    var reasonTags: [ReplacementReasonTag]
    var dismissed: Bool

    var appliance: Appliance?

    init(
        id: UUID = UUID(),
        suggestedYear: Int,
        reasonTags: [ReplacementReasonTag],
        dismissed: Bool = false,
        appliance: Appliance? = nil
    ) {
        self.id = id
        self.suggestedYear = suggestedYear
        self.reasonTags = reasonTags
        self.dismissed = dismissed
        self.appliance = appliance
    }
}
