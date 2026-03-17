import SwiftUI

struct ContentView: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(StoreViewModel.self)   private var storeVM
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem { Label("Today",   systemImage: "sun.max.fill") }
                .tag(0)

            StatsView()               // The Gratitude Garden
                .tabItem { Label("Garden",  systemImage: "leaf.fill") }
                .tag(1)

            HistoryView()
                .tabItem { Label("History", systemImage: "book.fill") }
                .tag(2)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .tint(DS.Colors.gold)
        .toolbarBackground(DS.Colors.navBar, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}
