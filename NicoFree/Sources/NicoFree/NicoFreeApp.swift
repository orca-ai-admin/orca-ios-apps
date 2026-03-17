import SwiftUI
import SwiftData
import UserNotifications

@main
struct NicoFreeApp: App {
    let container: ModelContainer
    @StateObject private var storeService = StoreService.shared

    init() {
        do {
            container = try ModelContainer(for: QuitSession.self, CravingEntry.self, NRTEntry.self)
        } catch {
            do {
                // Fallback: in-memory store so app always launches
                let config = ModelConfiguration(isStoredInMemoryOnly: true)
                container = try ModelContainer(
                    for: QuitSession.self, CravingEntry.self, NRTEntry.self,
                    configurations: config
                )
                print("⚠️ NicoFree: Using in-memory fallback: \(error)")
            } catch {
                preconditionFailure("Failed to create even an in-memory ModelContainer: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentRootView()
                .modelContainer(container)
                .environmentObject(storeService)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Root router: onboarding vs main app
struct ContentRootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]
    @EnvironmentObject private var storeService: StoreService

    var body: some View {
        Group {
            if activeSessions.isEmpty {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        .preferredColorScheme(.dark)
    }
}
