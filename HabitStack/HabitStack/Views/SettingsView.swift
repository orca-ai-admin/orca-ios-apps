import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject private var store: StoreKitService
    @Query private var habits: [Habit]
    @State private var showPaywall    = false
    @State private var showDeleteAll  = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true

    var body: some View {
        NavigationStack {
            Form {
                // Pro status
                Section {
                    if store.isPro {
                        HStack {
                            Label("HabitStack Pro", systemImage: "bolt.circle.fill")
                                .foregroundStyle(DS.Colors.accent)
                            Spacer()
                            Text("Active ✓")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(DS.Colors.success)
                        }
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                Label("Upgrade to Pro", systemImage: "bolt.circle.fill")
                                    .foregroundStyle(DS.Colors.accent)
                                Spacer()
                                Text("Unlock →")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(DS.Colors.accent)
                            }
                        }

                        Button {
                            Task { await store.restore() }
                        } label: {
                            Label("Restore Purchases", systemImage: "arrow.clockwise")
                                .foregroundStyle(DS.Colors.textPrimary)
                        }
                    }
                } header: {
                    Text("Subscription")
                }
                .listRowBackground(DS.Colors.surface)

                // About
                Section("About") {
                    HStack {
                        Text("Version")
                            .foregroundStyle(DS.Colors.textPrimary)
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                    Link(destination: URL(string: "https://orca-ai-admin.github.io/app-legal/habitstack/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundStyle(DS.Colors.textPrimary)
                    }
                    Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                        Label("Terms of Use", systemImage: "doc.text.fill")
                            .foregroundStyle(DS.Colors.textPrimary)
                    }
                }
                .listRowBackground(DS.Colors.surface)

                // Debug / Reset
                Section("Data") {
                    Button {
                        showDeleteAll = true
                    } label: {
                        Label("Delete All Habits", systemImage: "trash.fill")
                            .foregroundStyle(DS.Colors.danger)
                    }

                    Button {
                        hasCompletedOnboarding = false
                    } label: {
                        Label("Replay Onboarding", systemImage: "arrow.uturn.left")
                            .foregroundStyle(DS.Colors.textSecondary)
                    }
                }
                .listRowBackground(DS.Colors.surface)
            }
            .scrollContentBackground(.hidden)
            .background(DS.Colors.background)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .confirmationDialog(
                "Delete all habits and logs? This can't be undone.",
                isPresented: $showDeleteAll,
                titleVisibility: .visible
            ) {
                Button("Delete Everything", role: .destructive) {
                    deleteAll()
                }
            }
        }
    }

    private func deleteAll() {
        habits.forEach { ctx.delete($0) }
        try? ctx.save()
    }
}
