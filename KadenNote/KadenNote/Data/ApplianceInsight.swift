import Foundation

/// アイテム一覧を「対応が近い順」に並べるための派生情報。
/// 通知・履行記録などのロジックはPhase 2以降で拡張する。
struct ApplianceInsight {
    let nearestTaskDaysUntilDue: Int?
    let lifespanPercentUsed: Double?

    init(appliance: Appliance, now: Date = .now) {
        let tasks = appliance.consumableTasks ?? []
        nearestTaskDaysUntilDue = tasks
            .compactMap { $0.nextDueDate }
            .map { Calendar.current.dateComponents([.day], from: now, to: $0).day ?? 0 }
            .min()

        if let avgLifespanYears = appliance.category?.avgLifespanYears, avgLifespanYears > 0 {
            let elapsedDays = Calendar.current.dateComponents([.day], from: appliance.purchaseDate, to: now).day ?? 0
            let elapsedYears = Double(elapsedDays) / 365.0
            lifespanPercentUsed = max(0, (elapsedYears / avgLifespanYears) * 100)
        } else {
            lifespanPercentUsed = nil
        }
    }

    /// 値が小さいほど「対応が近い」。
    var urgencySortKey: Double {
        var score = Double.greatestFiniteMagnitude

        if let daysUntilDue = nearestTaskDaysUntilDue {
            score = min(score, Double(daysUntilDue))
        }
        if let percentUsed = lifespanPercentUsed, percentUsed >= 80 {
            // 買い替え目安到達済みは消耗品の緊急度に準じて扱う
            score = min(score, 100 - percentUsed)
        }
        return score
    }

    var isReplacementDue: Bool {
        (lifespanPercentUsed ?? 0) >= 80
    }
}
