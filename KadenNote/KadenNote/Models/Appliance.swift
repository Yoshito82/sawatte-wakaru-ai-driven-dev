import Foundation
import SwiftData

@Model
final class Appliance {
    var id: UUID
    var name: String
    var photoData: Data?
    var purchaseDate: Date
    var createdAt: Date
    var updatedAt: Date

    var category: ApplianceCategory?

    @Relationship(deleteRule: .cascade, inverse: \ConsumableTask.appliance)
    var consumableTasks: [ConsumableTask]? = []

    @Relationship(deleteRule: .cascade, inverse: \ReplacementSuggestion.appliance)
    var replacementSuggestions: [ReplacementSuggestion]? = []

    init(
        id: UUID = UUID(),
        name: String,
        category: ApplianceCategory?,
        photoData: Data? = nil,
        purchaseDate: Date,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.photoData = photoData
        self.purchaseDate = purchaseDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
