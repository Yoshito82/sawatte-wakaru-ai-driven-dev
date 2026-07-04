import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct AddApplianceView: View {
    var onSaved: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \ApplianceCategory.sortOrder) private var categories: [ApplianceCategory]

    @State private var selectedCategory: ApplianceCategory?
    @State private var name: String = ""
    @State private var lastAutoFilledName: String = ""
    @State private var purchaseDate: Date = .now
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("カテゴリを選択")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            CategoryPickerView(categories: categories, selected: $selectedCategory)
                        }

                        if let category = selectedCategory {
                            presetSummary(for: category)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("名前")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            TextField("例：エアコン（リビング）", text: $name)
                                .textFieldStyle(.plain)
                                .padding(14)
                                .cardStyle()
                                .foregroundStyle(Theme.textPrimary)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("購入日")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            DatePicker("購入日", selection: $purchaseDate, in: ...Date.now, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.graphical)
                                .padding(14)
                                .cardStyle()
                                .tint(Theme.accent)
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Text("写真（任意）")
                                .font(.headline)
                                .foregroundStyle(Theme.textPrimary)
                            PhotosPicker(selection: $photoItem, matching: .images) {
                                HStack {
                                    if let photoData, let uiImage = UIImage(data: photoData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 44, height: 44)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    } else {
                                        Image(systemName: "photo.on.rectangle")
                                            .foregroundStyle(Theme.accent)
                                    }
                                    Text(photoData == nil ? "写真を選択" : "写真を変更")
                                        .foregroundStyle(Theme.textPrimary)
                                    Spacer()
                                }
                                .padding(14)
                                .cardStyle()
                            }
                            .onChange(of: photoItem) { _, newItem in
                                Task {
                                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                        photoData = data
                                    }
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("アイテムを登録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(selectedCategory == nil || name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: selectedCategory) { _, newCategory in
            guard let newCategory, name == lastAutoFilledName else { return }
            name = newCategory.name
            lastAutoFilledName = newCategory.name
        }
    }

    private func presetSummary(for category: ApplianceCategory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("プリセット内容（あとから変更できます）")
                .font(.caption)
                .foregroundStyle(Theme.textTertiary)

            VStack(alignment: .leading, spacing: 6) {
                if let avgLifespanYears = category.avgLifespanYears {
                    Label("平均使用年数の目安：約\(formatted(avgLifespanYears))年", systemImage: "clock")
                }
                ForEach(category.consumableTemplates, id: \.label) { template in
                    Label("\(template.label)：\(template.cycleDays)日ごと", systemImage: template.type == .battery ? "battery.100" : "aqi.medium")
                }
                if !category.modelChangeMonths.isEmpty {
                    Label("型落ち狙いの時期：\(monthList(category.modelChangeMonths))", systemImage: "tag")
                }
                if !category.saleMonths.isEmpty {
                    Label("セール時期：\(monthList(category.saleMonths))", systemImage: "sparkles")
                }
            }
            .font(.footnote)
            .foregroundStyle(Theme.textSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    private func formatted(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", value)
            : String(format: "%.1f", value)
    }

    private func monthList(_ months: [Int]) -> String {
        months.map { "\($0)月" }.joined(separator: "・")
    }

    private func save() {
        guard let category = selectedCategory else { return }
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let finalName = trimmedName.isEmpty ? category.name : trimmedName

        let appliance = Appliance(
            name: finalName,
            category: category,
            photoData: photoData,
            purchaseDate: purchaseDate
        )
        modelContext.insert(appliance)

        for template in category.consumableTemplates {
            let nextDueDate = Calendar.current.date(byAdding: .day, value: template.cycleDays, to: purchaseDate) ?? purchaseDate
            let task = ConsumableTask(
                type: template.type,
                label: template.label,
                cycleDays: template.cycleDays,
                lastDoneDate: purchaseDate,
                nextDueDate: nextDueDate,
                appliance: appliance
            )
            modelContext.insert(task)
        }

        try? modelContext.save()
        onSaved()
        dismiss()
    }
}
