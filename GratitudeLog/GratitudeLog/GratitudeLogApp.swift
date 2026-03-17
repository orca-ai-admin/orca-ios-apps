import SwiftUI
import SwiftData

@main
struct GratitudeLogApp: App {
    let container: ModelContainer?
    @State private var journalVM: JournalViewModel?
    @State private var storeVM  = StoreViewModel()
    @State private var hasCompletedOnboarding: Bool

    init() {
        var c: ModelContainer?
        do {
            let schema = Schema([GratitudeEntry.self])
            c = try ModelContainer(for: schema, configurations: [
                ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            ])
        } catch {
            // Graceful degradation: use in-memory store so app remains usable
            let schema = Schema([GratitudeEntry.self])
            c = try? ModelContainer(for: schema, configurations: [
                ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            ])
        }
        container = c
        _journalVM = State(initialValue: c.map { JournalViewModel(modelContext: $0.mainContext) })
        _hasCompletedOnboarding = State(
            initialValue: UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
        )
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if let vm = journalVM, let c = container {
                    if hasCompletedOnboarding {
                        ContentView()
                            .environment(vm)
                            .environment(storeVM)
                            .modelContainer(c)
                    } else {
                        OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                            .environment(vm)
                    }
                } else {
                    databaseErrorView
                }
            }
            .preferredColorScheme(.dark)
        }
    }

    private var databaseErrorView: some View {
        ZStack {
            DS.Colors.background.ignoresSafeArea()
            VStack(spacing: DS.Space.lg) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(DS.Colors.amber)
                Text("Unable to Load")
                    .font(DS.Fonts.title)
                    .foregroundStyle(DS.Colors.textMain)
                Text("GratitudeLog couldn't open its journal. Please try restarting the app.")
                    .font(DS.Fonts.body)
                    .foregroundStyle(DS.Colors.textSub)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, DS.Space.xl)
            }
        }
    }
}
