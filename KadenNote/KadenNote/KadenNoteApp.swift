import SwiftUI
import SwiftData

@main
struct KadenNoteApp: App {
    let modelContainer: ModelContainer = {
        let schema = Schema([
            ApplianceCategory.self,
            Appliance.self,
            ConsumableTask.self,
            ReplacementSuggestion.self,
        ])
        let configuration = ModelConfiguration(schema: schema)
        return try! ModelContainer(for: schema, configurations: [configuration])
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(modelContainer)
    }
}

private struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.modelContext) private var modelContext
    @State private var isPresentingFirstRegistration = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                HomeView()
            } else {
                OnboardingView(onStart: { isPresentingFirstRegistration = true })
            }
        }
        .task {
            await CategoryPresetData.seedIfNeeded(context: modelContext)
        }
        .sheet(isPresented: $isPresentingFirstRegistration) {
            AddApplianceView(onSaved: { hasCompletedOnboarding = true })
        }
    }
}
