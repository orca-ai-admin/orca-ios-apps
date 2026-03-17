import SwiftUI
import SwiftData
import WidgetKit

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WaterEntry.date, order: .reverse) private var entries: [WaterEntry]
    @Query private var profiles: [UserProfile]

    @State private var viewModel = HomeViewModel()
    @State private var showingCustomAmount = false
    @State private var customAmountText = ""
    @State private var selectedBeverage: BeverageType = .water
    @State private var showingPaywall = false
    @State private var showBeverageSelector = false

    private var profile: UserProfile? { profiles.first }
    private var isPro: Bool { profile?.isPro == true }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.oceanBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.lg) {
                        // ─── Header ───
                        headerRow
                            .padding(.horizontal, DS.Space.md)

                        // ─── Hero Wave Drop ───
                        heroSection

                        // ─── Stat chips ───
                        statRow
                            .padding(.horizontal, DS.Space.md)

                        // ─── Beverage selector (Pro) ───
                        beverageRow
                            .padding(.horizontal, DS.Space.md)

                        // ─── Quick Add ───
                        quickAddSection
                            .padding(.horizontal, DS.Space.md)

                        // ─── Today's Log ───
                        todayLogSection
                            .padding(.horizontal, DS.Space.md)

                        Color.clear.frame(height: DS.Space.xl)
                    }
                    .padding(.top, DS.Space.sm)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingCustomAmount) { customAmountSheet }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
                    .preferredColorScheme(.dark)
            }
            .onChange(of: entries) { _, _ in refreshVM() }
            .onChange(of: profiles) { _, _ in refreshVM() }
            .onAppear { refreshVM() }
        }
    }

    // MARK: - Header
    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("HydroLog")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text(greetingText)
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            Spacer()
            NavigationLink {
                SettingsView(showingPaywall: $showingPaywall)
                    .preferredColorScheme(.dark)
            } label: {
                ZStack {
                    Circle()
                        .fill(DS.Colors.cardSurface)
                        .frame(width: 40, height: 40)
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            }
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = profile?.name.isEmpty == false ? profile!.name : nil
        let greeting: String
        switch hour {
        case 5..<12:  greeting = "Good morning"
        case 12..<17: greeting = "Good afternoon"
        case 17..<21: greeting = "Good evening"
        default:      greeting = "Stay hydrated"
        }
        if let name { return "\(greeting), \(name)" }
        return "\(greeting)"
    }

    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: DS.Space.sm) {
            WaterDropView(
                progress: viewModel.progressFraction,
                currentOz: viewModel.todayHydratedOz,
                goalOz: viewModel.dailyGoalOz,
                diameter: 230
            )

            if viewModel.progressFraction < 1.0 {
                let remaining = max(viewModel.dailyGoalOz - viewModel.todayHydratedOz, 0)
                Text(String(format: "%.0f oz to go", remaining))
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textSecondary)
            }
        }
    }

    // MARK: - Stat Chips
    private var statRow: some View {
        HStack(spacing: DS.Space.sm) {
            statChip(
                value: "\(viewModel.progressPercentage)%",
                label: "Progress",
                color: viewModel.goalMet ? DS.Colors.teal : DS.Colors.crystalBlue
            )
            statChip(
                value: String(format: "%.0f oz", viewModel.todayHydratedOz),
                label: "Today",
                color: DS.Colors.cyanLight
            )
            statChip(
                value: "\(viewModel.streak)d",
                label: "Streak",
                color: DS.Colors.coral
            )
        }
    }

    @ViewBuilder
    private func statChip(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .strokeBorder(color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Beverage Row
    private var beverageRow: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            HStack {
                Text("DRINK TYPE")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(DS.Colors.textTertiary)
                    .tracking(1.2)
                Spacer()
                if !isPro {
                    Button {
                        showingPaywall = true
                    } label: {
                        Label("Pro", systemImage: "star.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(DS.Colors.coral)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(DS.Colors.coral.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DS.Space.xs) {
                    ForEach(BeverageType.allCases, id: \.self) { bev in
                        beveragePill(bev)
                            .opacity(isPro ? 1.0 : (bev == .water ? 1.0 : 0.45))
                            .allowsHitTesting(isPro || bev == .water)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func beveragePill(_ bev: BeverageType) -> some View {
        let isSelected = selectedBeverage == bev
        let color = Color(hex: bev.tint)
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedBeverage = bev
            }
            if bev != .water && !isPro {
                showingPaywall = true
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: bev.icon)
                    .font(.system(size: 12))
                Text(bev.label)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                if bev.hydrationMultiplier < 1.0 {
                    Text("×\(String(format: "%.1f", bev.hydrationMultiplier))")
                        .font(.system(size: 10, design: .rounded))
                        .opacity(0.75)
                }
            }
            .foregroundStyle(isSelected ? .white : color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color : color.opacity(0.12))
            .clipShape(Capsule())
            .overlay(
                Capsule().strokeBorder(color.opacity(isSelected ? 0 : 0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Quick Add
    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("QUICK ADD")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(DS.Colors.textTertiary)
                .tracking(1.2)

            HStack(spacing: DS.Space.sm) {
                quickAddButton(oz: 8, label: "Glass", icon: "drop.fill")
                quickAddButton(oz: 16, label: "Bottle", icon: "drop.fill")
                quickAddButton(oz: 32, label: "Large", icon: "drop.fill")
                customAddButton
            }
        }
    }

    @ViewBuilder
    private func quickAddButton(oz: Double, label: String, icon: String) -> some View {
        Button {
            addWater(oz: oz, beverage: selectedBeverage)
        } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(DS.Colors.crystalBlue)
                Text("\(Int(oz))oz")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text(label)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(DS.Colors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .strokeBorder(DS.Colors.crystalBlue.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(WaterAddButtonStyle())
    }

    private var customAddButton: some View {
        Button {
            customAmountText = ""
            showingCustomAmount = true
        } label: {
            VStack(spacing: 5) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(DS.Colors.cyanLight)
                Text("Custom")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("any oz")
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(DS.Colors.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(DS.Colors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .strokeBorder(DS.Colors.cyanLight.opacity(0.25), lineWidth: 1)
            )
        }
        .buttonStyle(WaterAddButtonStyle())
    }

    // MARK: - Today's Log
    private var todayLogSection: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            HStack {
                Text("TODAY'S LOG")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(DS.Colors.textTertiary)
                    .tracking(1.2)
                Spacer()
                if !viewModel.todayEntries.isEmpty {
                    Text(String(format: "%.0f oz total", viewModel.todayTotalOz))
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.crystalBlue)
                }
            }

            if viewModel.todayEntries.isEmpty {
                HStack(spacing: DS.Space.sm) {
                    Image(systemName: "drop")
                        .foregroundStyle(DS.Colors.textTertiary)
                    Text("Tap a quick-add button to start tracking")
                        .font(DS.Fonts.body)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                .padding(DS.Space.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .hydroCard(padding: DS.Space.md)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(viewModel.todayEntries.enumerated()), id: \.element.id) { idx, entry in
                        HStack(spacing: DS.Space.sm) {
                            let bev = BeverageType(rawValue: entry.beverageTypeRaw) ?? .water
                            ZStack {
                                Circle()
                                    .fill(Color(hex: bev.tint).opacity(0.15))
                                    .frame(width: 32, height: 32)
                                Image(systemName: bev.icon)
                                    .font(.system(size: 13))
                                    .foregroundStyle(Color(hex: bev.tint))
                            }

                            VStack(alignment: .leading, spacing: 1) {
                                Text(String(format: "%.0f oz %@", entry.amount, bev.label))
                                    .font(DS.Fonts.body)
                                    .foregroundStyle(DS.Colors.textPrimary)
                                if bev.hydrationMultiplier < 1.0 {
                                    Text(String(format: "%.0f oz effective", entry.hydratedOz))
                                        .font(DS.Fonts.caption)
                                        .foregroundStyle(DS.Colors.textSecondary)
                                }
                            }

                            Spacer()

                            Text(entry.date, style: .time)
                                .font(DS.Fonts.caption)
                                .foregroundStyle(DS.Colors.textTertiary)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, DS.Space.md)
                        .contentShape(Rectangle())
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteEntry(id: entry.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }

                        if idx < viewModel.todayEntries.count - 1 {
                            Divider()
                                .background(DS.Colors.divider)
                                .padding(.leading, 52)
                        }
                    }
                }
                .background(DS.Colors.cardSurface)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: DS.Radius.lg)
                        .strokeBorder(DS.Colors.cardBorder, lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Custom Amount Sheet
    private var customAmountSheet: some View {
        NavigationStack {
            ZStack {
                DS.Colors.oceanBg.ignoresSafeArea()

                VStack(spacing: DS.Space.xl) {
                    // Mini wave drop preview
                    WaterDropView(
                        progress: Double(customAmountText) ?? 0 > 0
                            ? (viewModel.progressFraction + (Double(customAmountText) ?? 0) / viewModel.dailyGoalOz)
                            : viewModel.progressFraction,
                        currentOz: (Double(customAmountText) ?? 0) > 0
                            ? viewModel.todayHydratedOz + (Double(customAmountText) ?? 0)
                            : viewModel.todayHydratedOz,
                        goalOz: viewModel.dailyGoalOz,
                        diameter: 160
                    )
                    .padding(.top, DS.Space.lg)

                    VStack(spacing: DS.Space.sm) {
                        Text("How much?")
                            .font(DS.Fonts.title2)
                            .foregroundStyle(DS.Colors.textPrimary)

                        HStack {
                            TextField("0", text: $customAmountText)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundStyle(DS.Colors.crystalBlue)
                                .multilineTextAlignment(.center)
                                .frame(width: 120)

                            Text("oz")
                                .font(.system(size: 24, weight: .medium, design: .rounded))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }

                        // Quick amount chips
                        HStack(spacing: DS.Space.xs) {
                            ForEach([6.0, 8.0, 12.0, 16.0, 20.0], id: \.self) { oz in
                                Button("\(Int(oz))") {
                                    customAmountText = "\(Int(oz))"
                                }
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(DS.Colors.crystalBlue)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(DS.Colors.crystalBlue.opacity(0.12))
                                .clipShape(Capsule())
                            }
                        }
                    }

                    Spacer()

                    Button {
                        if let oz = Double(customAmountText), oz > 0 {
                            addWater(oz: oz, beverage: selectedBeverage)
                            showingCustomAmount = false
                        }
                    } label: {
                        HStack {
                            Image(systemName: "drop.fill")
                            Text("Add Water")
                                .font(DS.Fonts.headline)
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            (Double(customAmountText) ?? 0) > 0
                                ? DS.Colors.crystalBlue
                                : DS.Colors.cardSurface
                        )
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
                    }
                    .disabled((Double(customAmountText) ?? 0) <= 0)
                    .padding(.horizontal, DS.Space.md)
                    .padding(.bottom, DS.Space.lg)
                }
            }
            .navigationTitle("Custom Amount")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.oceanBg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingCustomAmount = false }
                        .foregroundStyle(DS.Colors.crystalBlue)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Helpers
    private func addWater(oz: Double, beverage: BeverageType) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        let entry = WaterEntry(amount: oz, beverageType: beverage)
        modelContext.insert(entry)
        try? modelContext.save()
        updateWidget()
        refreshVM()
    }

    private func deleteEntry(id: UUID) {
        if let match = entries.first(where: { $0.id == id }) {
            modelContext.delete(match)
            try? modelContext.save()
            updateWidget()
            refreshVM()
        }
    }

    private func refreshVM() {
        viewModel.refreshFromEntries(entries, profile: profile)
    }

    private func updateWidget() {
        let today = Calendar.current.startOfDay(for: .now)
        let total = entries
            .filter { Calendar.current.startOfDay(for: $0.date) == today }
            .reduce(0.0) { $0 + $1.hydratedOz }
        let goal = profile?.dailyGoalOz ?? 64
        let defaults = UserDefaults(suiteName: "group.com.hydrolog.app")
        defaults?.set(total, forKey: "todayTotal")
        defaults?.set(goal, forKey: "dailyGoal")
        WidgetCenter.shared.reloadTimelines(ofKind: "HydroLogWidget")
    }
}

// MARK: - Button style with spring bounce
struct WaterAddButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.55), value: configuration.isPressed)
    }
}

// MARK: - Preview
#Preview {
    HomeView()
        .modelContainer(for: [WaterEntry.self, UserProfile.self], inMemory: true)
        .preferredColorScheme(.dark)
}
