import SwiftUI

struct CategoryPickerView: View {
    let categories: [ApplianceCategory]
    @Binding var selected: ApplianceCategory?

    private let columns = [GridItem(.adaptive(minimum: 96), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(categories) { category in
                let isSelected = selected?.id == category.id
                Button {
                    selected = category
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: category.sfSymbolName)
                            .font(.system(size: 20))
                            .foregroundStyle(isSelected ? .white : Theme.accent)
                            .frame(width: 40, height: 40)
                            .background(isSelected ? Theme.accent : Theme.accent.opacity(0.14))
                            .clipShape(Circle())

                        Text(category.name)
                            .font(.caption)
                            .foregroundStyle(Theme.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .cardStyle(borderColor: isSelected ? Theme.accent : Theme.cardBorder)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
