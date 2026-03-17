import SwiftUI
import SwiftData

@main
struct HabitStackApp: App {
    @StateObject private var store = StoreKitService.shared
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Habit.self,
            HabitChain.self,
            HabitLog.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            // Attempt recovery: delete corrupted store and recreate
            let storeURL = URL.applicationSupportDirectory.appending(path: "default.store")
            try? FileManager.default.removeItem(at: storeURL)

            do {
                return try ModelContainer(for: schema, configurations: [config])
            } catch let secondError {
                // Last resort: in-memory container so app stays alive
                print("[HabitStack] Persistent store failed, using in-memory: \(secondError)")
                let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                if let container = try? ModelContainer(for: schema, configurations: [fallback]) {
                    return container
                }
                // Only fatalError if even in-memory fails — schema error
                fatalError("[HabitStack] Cannot create model container: \(secondError)")
            }
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingView()
                }
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(sharedModelContainer)
        .environmentObject(store)
    }
}
