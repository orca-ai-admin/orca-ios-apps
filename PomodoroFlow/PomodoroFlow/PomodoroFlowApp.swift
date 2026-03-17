// PomodoroFlowApp.swift — PomodoroFlow
import SwiftUI
import SwiftData

@main
struct PomodoroFlowApp: App {
    @State private var settings = AppSettings.shared

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([PomodoroSession.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            Group {
                if settings.hasCompletedOnboarding {
                    ContentView()
                } else {
                    OnboardingView()
                }
            }
            .preferredColorScheme(.dark)
        }
        .modelContainer(sharedModelContainer)
    }
}
