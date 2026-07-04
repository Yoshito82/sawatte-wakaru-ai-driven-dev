import SwiftUI

struct ApplianceCardView: View {
    let appliance: Appliance

    private var insight: ApplianceInsight { ApplianceInsight(appliance: appliance) }

    private var yearsUsed: Int {
        Calendar.current.dateComponents([.year], from: appliance.purchaseDate, to: .now).year ?? 0
    }

    private var purchaseDateText: String {
        appliance.purchaseDate.formatted(.dateTime.year().month().locale(Locale(identifier: "ja_JP")))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.accent.opacity(0.25))
                    Image(systemName: appliance.category?.sfSymbolName ?? "shippingbox")
                        .foregroundStyle(.white)
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(appliance.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Text("購入：\(purchaseDateText)（\(yearsUsed)年目）")
                        .font(.caption2)
                        .foregroundStyle(Theme.textTertiary)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
            }

            let tasks = appliance.consumableTasks ?? []
            if !tasks.isEmpty || insight.isReplacementDue {
                HStack(spacing: 6) {
                    ForEach(tasks, id: \.id) { task in
                        taskBadge(for: task)
                    }
                    if insight.isReplacementDue {
                        badge(text: "買い替え検討", systemImage: "arrow.down.right.circle.fill", status: .urgent)
                    }
                }
            } else {
                badge(text: "問題なし", systemImage: "checkmark.circle.fill", status: .ok)
            }
        }
        .padding(14)
        .cardStyle(borderColor: insight.isReplacementDue ? Theme.Status.urgent.border : Theme.cardBorder)
    }

    private func taskBadge(for task: ConsumableTask) -> some View {
        let daysUntilDue = task.nextDueDate.map {
            Calendar.current.dateComponents([.day], from: .now, to: $0).day ?? 0
        }
        let status = Self.status(forDaysUntilDue: daysUntilDue)
        let label: String
        if let daysUntilDue {
            if daysUntilDue < 0 {
                label = "\(-daysUntilDue)日超過"
            } else if daysUntilDue == 0 {
                label = "今日"
            } else {
                label = "\(daysUntilDue)日後"
            }
        } else {
            label = task.label
        }
        return badge(
            text: label,
            systemImage: task.type == .battery ? "battery.100" : "aqi.medium",
            status: status
        )
    }

    private func badge(text: String, systemImage: String, status: Theme.Status) -> some View {
        Label(text, systemImage: systemImage)
            .font(.caption2.weight(.medium))
            .foregroundStyle(status.tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(status.background)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(status.border, lineWidth: 1))
    }

    private static func status(forDaysUntilDue days: Int?) -> Theme.Status {
        guard let days else { return .ok }
        if days < 0 { return .overdue }
        if days <= 7 { return .urgent }
        if days <= 30 { return .soon }
        return .ok
    }
}
