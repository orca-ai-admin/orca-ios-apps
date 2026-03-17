import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WaterEntry.date, order: .reverse) private var entries: [WaterEntry]
    @Query private var profiles: [UserProfile]

    @State private var viewModel = HistoryViewModel()
    @State private var showingPaywall = false
    @State private var chartReady = false

    private var goalOz: Double  { profiles.first?.dailyGoalOz ?? 64 }
    private var isPro: Bool     { profiles.first?.isPro == true }

    private var visibleEntries: [WaterEntry] {
        if isPro { return Array(entries) }
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: .now) ?? .now
        return entries.filter { $0.date >= cutoff }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.oceanBg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.lg) {
                        // Summary stats
                        summarySection

                        // 7-day chart
                        chartSection

                        // Free tier upsell
                        if !isPro {
                            proUnlockBanner
                        }

                        // Entry history
                        entryListSection

                        Color.clear.frame(height: DS.Space.xl)
                    }
                    .padding(DS.Space.md)
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(DS.Colors.oceanBg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear { viewModel.refresh(entries: entries, goalOz: goalOz) }
            .onChange(of: entries) { _, _ in viewModel.refresh(entries: entries, goalOz: goalOz) }
            .sheet(isPresented: $showingPaywall) {
                PaywallView().preferredColorScheme(.dark)
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Summary
    private var summarySection: some View {
        HStack(spacing: DS.Space.sm) {
            summaryCard(value: "\(viewModel.weeklyGoalDays)/7",
                        label: "Days Met",
                        icon: "checkmark.circle.fill",
                        color: DS.Colors.teal)
            summaryCard(value: String(format: "%.0f oz", viewModel.weeklyAverage),
                        label: "Daily Avg",
                        icon: "chart.bar.fill",
                        color: DS.Colors.crystalBlue)
            summaryCard(value: "\(viewModel.currentStreak)d",
                        label: "Streak",
                        icon: "flame.fill",
                        color: DS.Colors.coral)
        }
    }

    @ViewBuilder
    private func summaryCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: DS.Space.xs) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Colors.textPrimary)
                .contentTransition(.numericText())
            Text(label)
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(DS.Space.sm)
        .background(DS.Colors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .strokeBorder(DS.Colors.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - Chart
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("LAST 7 DAYS")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(DS.Colors.textTertiary)
                .tracking(1.2)

            Chart {
                ForEach(viewModel.weeklyData) { day in
                    BarMark(
                        x: .value("Day", day.label),
                        y: .value("Oz", chartReady ? day.totalOz : 0)
                    )
                    .foregroundStyle(
                        day.goalMet
                            ? DS.Colors.teal.gradient
                            : DS.Colors.crystalBlue.gradient
                    )
                    .cornerRadius(6)
                    .annotation(position: .top) {
                        if day.totalOz > 0 {
                            Text(String(format: "%.0f", day.totalOz))
                                .font(.system(size: 9, design: .rounded))
                                .foregroundStyle(DS.Colors.textTertiary)
                        }
                    }
                }

                RuleMark(y: .value("Goal", goalOz))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                    .foregroundStyle(DS.Colors.coral.opacity(0.8))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Goal")
                            .font(.system(size: 9, design: .rounded))
                            .foregroundStyle(DS.Colors.coral)
                    }
            }
            .frame(height: 180)
            .chartYAxis {
                AxisMarks(position: .leading) { val in
                    AxisValueLabel {
                        if let v = val.as(Double.self) {
                            Text(String(format: "%.0f", v))
                                .font(.system(size: 9, design: .rounded))
                                .foregroundStyle(DS.Colors.textTertiary)
                        }
                    }
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(DS.Colors.divider)
                }
            }
            .chartXAxis {
                AxisMarks { val in
                    AxisValueLabel {
                        if let label = val.as(String.self) {
                            Text(label)
                                .font(.system(size: 10, design: .rounded))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }
                }
            }
            .animation(.spring(response: 0.6, dampingFraction: 0.75), value: chartReady)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    chartReady = true
                }
            }
        }
        .hydroCard()
    }

    // MARK: - Pro Banner
    private var proUnlockBanner: some View {
        Button { showingPaywall = true } label: {
            HStack(spacing: DS.Space.sm) {
                ZStack {
                    Circle().fill(DS.Colors.coral.opacity(0.15)).frame(width: 40, height: 40)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(DS.Colors.coral)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock Full History")
                        .font(DS.Fonts.body)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Pro shows all-time trends, streaks & insights")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textTertiary)
            }
            .padding(DS.Space.md)
            .background(DS.Colors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.lg)
                    .strokeBorder(DS.Colors.coral.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Entry List
    private var entryListSection: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text(isPro ? "ALL ENTRIES" : "LAST 7 DAYS")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(DS.Colors.textTertiary)
                .tracking(1.2)

            if visibleEntries.isEmpty {
                VStack(spacing: DS.Space.sm) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(DS.Colors.crystalBlue.opacity(0.4))
                    Text("No entries yet")
                        .font(DS.Fonts.body)
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text("Start logging on the Home tab")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(DS.Space.xl)
                .hydroCard()
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(groupedEntries.enumerated()), id: \.element.key) { idx, group in
                        // Section header
                        HStack {
                            Text(group.label)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(DS.Colors.textSecondary)
                            Spacer()
                            Text(String(format: "%.0f oz", group.total))
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(
                                    group.total >= goalOz ? DS.Colors.teal : DS.Colors.crystalBlue
                                )
                            if group.total >= goalOz {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(DS.Colors.teal)
                            }
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, DS.Space.md)
                        .background(DS.Colors.cardSurface.opacity(0.7))

                        ForEach(group.entries) { entry in
                            let bev = entry.beverageType
                            HStack(spacing: DS.Space.sm) {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: bev.tint).opacity(0.15))
                                        .frame(width: 32, height: 32)
                                    Image(systemName: bev.icon)
                                        .font(.system(size: 13))
                                        .foregroundStyle(Color(hex: bev.tint))
                                }

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(String(format: "%.0f oz — %@", entry.amount, bev.label))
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
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    modelContext.delete(entry)
                                    try? modelContext.save()
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }

                            if entry.id != group.entries.last?.id {
                                Divider()
                                    .background(DS.Colors.divider)
                                    .padding(.leading, 52)
                            }
                        }

                        if idx < groupedEntries.count - 1 {
                            Divider().background(DS.Colors.divider)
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

    // MARK: - Grouping
    private var groupedEntries: [EntryGroup] {
        let calendar = Calendar.current
        var groups: [Date: [WaterEntry]] = [:]
        for entry in visibleEntries {
            let day = calendar.startOfDay(for: entry.date)
            groups[day, default: []].append(entry)
        }
        return groups.keys.sorted(by: >).map { day in
            EntryGroup(
                key: day,
                label: dayLabel(day),
                entries: (groups[day] ?? []).sorted { $0.date > $1.date },
                total: (groups[day] ?? []).reduce(0) { $0 + $1.hydratedOz }
            )
        }
    }

    private func dayLabel(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date)     { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        let f = DateFormatter(); f.dateStyle = .medium
        return f.string(from: date)
    }
}

struct EntryGroup {
    let key: Date
    let label: String
    let entries: [WaterEntry]
    let total: Double
}

// MARK: - Preview
#Preview {
    HistoryView()
        .modelContainer(for: [WaterEntry.self, UserProfile.self], inMemory: true)
        .preferredColorScheme(.dark)
}
