import SwiftUI
import SwiftData

struct HomeView: View {
    @Query private var appliances: [Appliance]
    @State private var isPresentingAddSheet = false

    private var sortedAppliances: [Appliance] {
        appliances.sorted {
            ApplianceInsight(appliance: $0).urgencySortKey < ApplianceInsight(appliance: $1).urgencySortKey
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if appliances.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(sortedAppliances, id: \.id) { appliance in
                                ApplianceCardView(appliance: appliance)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("ホーム")
            .toolbarBackground(Theme.background, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isPresentingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isPresentingAddSheet) {
            AddApplianceView(onSaved: {})
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "shippingbox")
                .font(.system(size: 44))
                .foregroundStyle(Theme.textTertiary)
            Text("登録された家電・日用品はまだありません")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Button {
                isPresentingAddSheet = true
            } label: {
                Text("最初のアイテムを登録")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Theme.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(32)
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [ApplianceCategory.self, Appliance.self, ConsumableTask.self, ReplacementSuggestion.self], inMemory: true)
}
