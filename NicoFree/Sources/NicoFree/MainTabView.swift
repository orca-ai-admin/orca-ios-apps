import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var storeService: StoreService
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Today", systemImage: "flame.fill")
                }
                .tag(0)

            HealthTimelineView()
                .tabItem {
                    Label("Health", systemImage: "heart.fill")
                }
                .tag(1)

            ChartsView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }
                .tag(2)

            UrgeToolsView()
                .tabItem {
                    Label("Tools", systemImage: "wind")
                }
                .tag(3)
        }
        .tint(DS.Colors.gold)
        .preferredColorScheme(.dark)
    }
}
