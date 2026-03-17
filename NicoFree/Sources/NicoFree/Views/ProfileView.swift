import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]
    @EnvironmentObject private var storeService: StoreService

    @State private var showPaywall = false
    @State private var showResetConfirm = false

    private var session: QuitSession? { activeSessions.first }

    var body: some View {
        ZStack {
            DS.Colors.appBackground.ignoresSafeArea()

            List {
                // Pro status
                if storeService.isPro {
                    proStatusSection
                } else {
                    upgradeSection
                }

                // Stats
                if let s = session {
                    statsSection(s)
                }

                // Settings
                settingsSection

                // Links
                linksSection
            }
            .scrollContentBackground(.hidden)
            .listRowBackground(DS.Colors.cardBackground)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showPaywall) { PaywallView().environmentObject(storeService) }
        .confirmationDialog(
            "This will erase your current streak and start fresh. Are you sure?",
            isPresented: $showResetConfirm,
            titleVisibility: .visible
        ) {
            Button("Reset & Start Over", role: .destructive) { resetSession() }
            Button("Cancel", role: .cancel) {}
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Pro status banner
    @ViewBuilder
    private var proStatusSection: some View {
        Section {
            HStack(spacing: DS.Space.sm) {
                Image(systemName: "crown.fill")
                    .foregroundStyle(DS.Colors.gold)
                    .font(.system(size: 18))
                VStack(alignment: .leading, spacing: 2) {
                    Text("NicoFree Pro")
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("All features unlocked")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }
            .padding(.vertical, DS.Space.xs)
            .listRowBackground(DS.Colors.cardBackground)
        }
    }

    // MARK: - Upgrade CTA
    @ViewBuilder
    private var upgradeSection: some View {
        Section {
            Button {
                showPaywall = true
            } label: {
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(DS.Colors.gold)
                        .font(.system(size: 18))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Upgrade to Pro")
                            .font(DS.Fonts.subhead)
                            .foregroundStyle(DS.Colors.gold)
                        Text("Unlock full timeline & insights")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }
            .listRowBackground(DS.Colors.cardBackground)
        }
    }

    // MARK: - Stats
    @ViewBuilder
    private func statsSection(_ s: QuitSession) -> some View {
        Section(header: Text("YOUR JOURNEY").font(DS.Fonts.micro).foregroundStyle(DS.Colors.gold).kerning(2)) {
            statRow("calendar", "Quit Date", s.quitDate.formatted(date: .abbreviated, time: .shortened))
            statRow("smoke", "Cigarettes per Day", "\(s.cigarettesPerDay)")
            statRow("dollarsign.circle", "Pack Price", s.packPrice.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))
            statRow("number", "Pack Size", "\(s.packSize)")
            statRow("trophy", "Best Streak", "\(s.longestStreakDays) days")
        }
        .listRowBackground(DS.Colors.cardBackground)
    }

    @ViewBuilder
    private func statRow(_ icon: String, _ label: String, _ value: String) -> some View {
        HStack {
            Label(label, systemImage: icon)
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textSecondary)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(DS.Colors.gold, DS.Colors.textSecondary)
            Spacer()
            Text(value)
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textMuted)
        }
        .padding(.vertical, DS.Space.xs)
    }

    // MARK: - Settings
    @ViewBuilder
    private var settingsSection: some View {
        Section(header: Text("SETTINGS").font(DS.Fonts.micro).foregroundStyle(DS.Colors.gold).kerning(2)) {
            Button {
                Task { await storeService.restorePurchases() }
            } label: {
                Label("Restore Purchases", systemImage: "arrow.clockwise")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .listRowBackground(DS.Colors.cardBackground)

            Button(role: .destructive) {
                showResetConfirm = true
            } label: {
                Label("Reset Streak", systemImage: "arrow.counterclockwise")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.danger)
            }
            .listRowBackground(DS.Colors.cardBackground)
        }
    }

    // MARK: - Links
    @ViewBuilder
    private var linksSection: some View {
        Section {
            Link(destination: URL(string: "https://orca-ai-admin.github.io/app-legal/nicofree/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised.fill")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .listRowBackground(DS.Colors.cardBackground)

            Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                Label("Terms of Use", systemImage: "doc.text")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .listRowBackground(DS.Colors.cardBackground)
        }
    }

    private func resetSession() {
        guard let s = session else { return }
        let streak = s.currentStreakDays
        if streak > s.longestStreakDays { s.longestStreakDays = streak }
        s.isActive = false
        let fresh = QuitSession(
            quitDate: Date(),
            cigarettesPerDay: s.cigarettesPerDay,
            packPrice: s.packPrice,
            packSize: s.packSize,
            motivation: s.motivation
        )
        modelContext.insert(fresh)
    }
}
