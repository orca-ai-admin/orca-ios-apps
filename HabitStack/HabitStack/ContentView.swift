import SwiftUI
import SwiftData

// MARK: - Main Tab View

struct ContentView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Today", systemImage: "house.fill")
                }

            ChainsView()
                .tabItem {
                    Label("Stacks", systemImage: "link.circle.fill")
                }

            InsightsView()
                .tabItem {
                    Label("Insights", systemImage: "chart.bar.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(DS.Colors.accent)
        .preferredColorScheme(.dark)
        .onAppear {
            // Style the tab bar
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(DS.Colors.surface)
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(DS.Colors.textMuted)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor(DS.Colors.textMuted)
            ]
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(DS.Colors.accent)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(DS.Colors.accent)
            ]
            UITabBar.appearance().standardAppearance   = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
