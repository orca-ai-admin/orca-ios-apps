// ContentView.swift — PomodoroFlow
import SwiftUI

struct ContentView: View {
    @State private var timerVM  = TimerViewModel()
    @State private var selected = 0

    var body: some View {
        TabView(selection: $selected) {
            TimerView(timerVM: timerVM)
                .tabItem {
                    Label("Timer", systemImage: selected == 0 ? "timer.circle.fill" : "timer.circle")
                }
                .tag(0)

            DashboardView()
                .tabItem {
                    Label("Today", systemImage: selected == 1 ? "sun.max.fill" : "sun.max")
                }
                .tag(1)

            StatsView()
                .tabItem {
                    Label("Analytics", systemImage: selected == 2 ? "chart.bar.fill" : "chart.bar")
                }
                .tag(2)

            SessionLogView()
                .tabItem {
                    Label("Log", systemImage: selected == 3 ? "list.clipboard.fill" : "list.clipboard")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(4)
        }
        .tint(DS.Colors.focus)
        .preferredColorScheme(.dark)
        // Dark-tint the tab bar
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(DS.Colors.cardBg)
            UITabBar.appearance().standardAppearance  = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
