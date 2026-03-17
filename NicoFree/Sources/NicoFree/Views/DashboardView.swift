import SwiftUI
import SwiftData

// MARK: - Dashboard — VICTORIOUS hero screen
// This is what users open 5–10x a day in week one. Make it count.
struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]

    @StateObject private var vm = QuitViewModel()
    @State private var showCravingSheet   = false
    @State private var showCravingHistory = false
    @State private var showRelapseConfirm = false
    @State private var newMilestone: HealthMilestone?
    @State private var prevMilestoneCount = 0
    @State private var progressFill: Double = 0
    @State private var heroAppeared = false

    private var session: QuitSession? { activeSessions.first }

    // Rotating daily motivation — real, not cheesy
    private static let motivations: [String] = [
        "Every cigarette you don't smoke is a battle you've won.",
        "Your lungs are healing right now. Literally, right now.",
        "Nicotine withdrawal peaks at 72 hours. After that, it gets easier.",
        "The cravings are loudest because they're losing.",
        "You've already proven you can do hard things.",
        "In one year, your heart disease risk drops by half.",
        "A craving lasts about 3–5 minutes. You're stronger than 5 minutes.",
        "Your sense of smell returns. Food tastes better. Life tastes better.",
        "Every smoke-free day adds minutes back to your life.",
        "The hardest part is the part you've already done.",
        "You didn't quit smoking. You chose freedom.",
        "Your blood oxygen levels are rising. Right now.",
        "Thousands of ex-smokers quit on their first real attempt. You're one of them.",
    ]

    private var todayMotivation: String {
        let idx = (Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0)
        return Self.motivations[idx % Self.motivations.count]
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.md) {
                        navBar
                        heroCard
                        if let milestone = vm.nextMilestone {
                            nextMilestoneCard(milestone)
                        }
                        statsRow
                        actionButtons
                        motivationCard
                        Spacer(minLength: DS.Space.xxl)
                    }
                    .padding(.horizontal, DS.Space.md)
                    .padding(.top, DS.Space.sm)
                }
            }
            .onAppear {
                if let s = session {
                    vm.startTimer(for: s)
                    prevMilestoneCount = HealthMilestones.achievedMilestones(since: s.quitDate).count
                    withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.2)) {
                        heroAppeared = true
                        progressFill = vm.nextMilestoneProgress
                    }
                }
            }
            .onDisappear { vm.stopTimer() }
            .onChange(of: vm.elapsedSeconds) { _, _ in onTick() }
            .sheet(isPresented: $showCravingSheet)   { CravingLogView() }
            .sheet(isPresented: $showCravingHistory) { CravingHistoryView() }
            .sheet(item: $newMilestone)              { MilestoneView(milestone: $0) }
            .confirmationDialog(
                "It's okay — every champion faces setbacks. Ready to start fresh?",
                isPresented: $showRelapseConfirm,
                titleVisibility: .visible
            ) {
                Button("Start Fresh", role: .destructive) {
                    if let s = session {
                        vm.resetWithCompassion(session: s, modelContext: modelContext)
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Nav Bar
    @ViewBuilder
    private var navBar: some View {
        HStack {
            Text("NicoFree")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Colors.gold)
            Spacer()
            NavigationLink(destination: ProfileView()) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 17))
                    .foregroundStyle(DS.Colors.textMuted)
            }
        }
        .padding(.top, DS.Space.sm)
    }

    // MARK: - Hero Card: Giant streak number
    @ViewBuilder
    private var heroCard: some View {
        VStack(spacing: DS.Space.xs) {
            // "DAY" label
            Text("DAY")
                .font(DS.Fonts.heroLabel)
                .foregroundStyle(DS.Colors.textMuted)
                .kerning(6)
                .padding(.top, DS.Space.lg)

            // The number — massive, thin, gold
            Text("\(vm.smokeFreeDays)")
                .font(DS.Fonts.heroNumber(size: heroAppeared ? 96 : 72))
                .foregroundStyle(DS.Colors.gold)
                .contentTransition(.numericText(countsDown: false))
                .animation(.spring(duration: 0.5), value: vm.smokeFreeDays)
                .shadow(color: DS.Colors.goldGlow, radius: 20)

            Text("SMOKE FREE")
                .font(DS.Fonts.heroLabel)
                .foregroundStyle(DS.Colors.textMuted)
                .kerning(4)

            // Sub-timer: hrs · min · sec
            HStack(spacing: DS.Space.md) {
                HeroSubCounter(value: vm.remainingHours,   unit: "HR")
                Text("·")
                    .font(.system(size: 16, weight: .ultraLight))
                    .foregroundStyle(DS.Colors.textMuted)
                HeroSubCounter(value: vm.remainingMinutes, unit: "MIN")
                Text("·")
                    .font(.system(size: 16, weight: .ultraLight))
                    .foregroundStyle(DS.Colors.textMuted)
                HeroSubCounter(value: vm.remainingSeconds, unit: "SEC")
            }
            .padding(.top, DS.Space.xs)
            .padding(.bottom, DS.Space.lg)
        }
        .frame(maxWidth: .infinity)
        .goldCard(glowing: vm.smokeFreeDays > 0)
    }

    // MARK: - Next Milestone Card
    @ViewBuilder
    private func nextMilestoneCard(_ milestone: HealthMilestone) -> some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            HStack(alignment: .center, spacing: DS.Space.sm) {
                Image(systemName: milestone.icon)
                    .font(.system(size: 22))
                    .foregroundStyle(DS.Colors.gold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("NEXT MILESTONE")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.gold)
                        .kerning(2)
                    Text(milestone.title)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textPrimary)
                }
                Spacer()
                let remaining = milestone.timeInterval - (session.map { Date().timeIntervalSince($0.quitDate) } ?? 0)
                Text(formatRemaining(remaining))
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.gold)
                    .monospacedDigit()
            }

            // Animated progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(DS.Colors.gold.opacity(0.12))
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            LinearGradient(
                                colors: [DS.Colors.goldMuted, DS.Colors.gold],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geo.size.width * progressFill, 4), height: 4)
                }
            }
            .frame(height: 4)

            Text(milestone.description)
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Stats Row
    @ViewBuilder
    private var statsRow: some View {
        HStack(spacing: DS.Space.sm) {
            // Money saved
            statCell(
                icon: "dollarsign.circle.fill",
                iconColor: DS.Colors.emerald,
                value: vm.moneySaved.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")),
                label: "Saved"
            )
            // Cigarettes not smoked
            let notSmoked = (session?.cigarettesPerDay ?? 0) * vm.smokeFreeDays
            statCell(
                icon: "xmark.circle.fill",
                iconColor: DS.Colors.gold,
                value: "\(notSmoked)",
                label: "Not Smoked"
            )
        }
    }

    @ViewBuilder
    private func statCell(icon: String, iconColor: Color, value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(iconColor)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .contentTransition(.numericText(countsDown: false))
            Text(label)
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Action Buttons
    @ViewBuilder
    private var actionButtons: some View {
        VStack(spacing: DS.Space.sm) {
            Button("I Had a Craving") { showCravingSheet = true }
                .buttonStyle(GoldSecondaryButtonStyle())

            Button("View Craving History") { showCravingHistory = true }
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Space.sm)

            Button {
                showRelapseConfirm = true
            } label: {
                Text("I Relapsed")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.danger.opacity(0.7))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Space.sm)
            }
        }
    }

    // MARK: - Motivation Card
    @ViewBuilder
    private var motivationCard: some View {
        HStack(alignment: .top, spacing: DS.Space.sm) {
            Image(systemName: "quote.opening")
                .font(.system(size: 20, weight: .thin))
                .foregroundStyle(DS.Colors.gold.opacity(0.55))
                .padding(.top, 2)
            Text(todayMotivation)
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textSecondary)
                .italic()
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    // MARK: - Helpers
    private func formatRemaining(_ interval: TimeInterval) -> String {
        guard interval > 0 else { return "✓ Achieved" }
        let d = Int(interval / 86400)
        let h = Int(interval / 3600) % 24
        let m = Int(interval / 60) % 60
        if d > 0 { return "\(d)d \(h)h" }
        if h > 0 { return "\(h)h \(m)m" }
        return "\(m)m left"
    }

    private func onTick() {
        guard let s = session else { return }
        let achieved = HealthMilestones.achievedMilestones(since: s.quitDate)
        if achieved.count > prevMilestoneCount {
            newMilestone = achieved.last
            prevMilestoneCount = achieved.count
        }
        withAnimation(.easeOut(duration: 0.4)) {
            progressFill = vm.nextMilestoneProgress
        }
    }
}

// MARK: - Hero Sub Counter
private struct HeroSubCounter: View {
    let value: Int
    let unit: String

    var body: some View {
        VStack(spacing: 1) {
            Text(String(format: "%02d", value))
                .font(.system(size: 17, weight: .light, design: .monospaced))
                .foregroundStyle(DS.Colors.textSecondary)
                .contentTransition(.numericText(countsDown: false))
                .animation(.spring(duration: 0.3), value: value)
            Text(unit)
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textMuted)
                .kerning(1)
        }
    }
}

// MARK: - Stat Card (exported for other views)
struct ChronicleStatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Colors.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(label)
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Space.md)
        .goldCard()
    }
}
