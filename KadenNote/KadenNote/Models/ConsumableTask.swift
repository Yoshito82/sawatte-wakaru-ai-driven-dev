import Foundation
import SwiftData

@Model
final class ConsumableTask {
    var id: UUID
    var type: ConsumableTaskType
    var label: String
    var cycleDays: Int
    var lastDoneDate: Date?
    var nextDueDate: Date?

    var appliance: Appliance?

    init(
        id: UUID = UUID(),
        type: ConsumableTaskType,
        label: String,
        cycleDays: Int,
        lastDoneDate: Date? = nil,
        nextDueDate: Date? = nil,
        appliance: Appliance? = nil
    ) {
        self.id = id
        self.type = type
        self.label = label
        self.cycleDays = cycleDays
        self.lastDoneDate = lastDoneDate
        self.nextDueDate = nextDueDate
        self.appliance = appliance
    }
}
