// StatsView.swift — PomodoroFlow
// Weekly analytics: heat map, peak productivity windows, focus goal
import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \PomodoroSession.date, order: .reverse) private var allSessions: [PomodoroSession]
    @State private var storeKit = StoreKitManager.shared
    @State private var showingPaywall = false
    @State private var settings = AppSettings.shared

    private var completedWork: [PomodoroSession] {
        allSessions.filter { $0.completed && !$0.interrupted && $0.sessionType == .work }
    }

    // MARK: - Weekly Stats

    private var weeklyMinutes: Int {
        let cal = Calendar.current
        let start = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date())) ?? Date()
        return completedWork.filter { $0.date >= start }.reduce(0) { $0 + $1.durationMinutes }
    }

    private var weeklyGoalMinutes: Int { settings.weeklyFocusGoalMinutes }

    private var weeklyGoalProgress: Double {
        guard weeklyGoalMinutes > 0 else { return 0 }
        return min(Double(weeklyMinutes) / Double(weeklyGoalMinutes), 1.0)
    }

    private var weeklyBarData: [DayBucket] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return (0..<7).reversed().compactMap { offset -> DayBucket? in
            guard let day = cal.date(byAdding: .day, value: -offset, to: today),
                  let next = cal.date(byAdding: .day, value: 1, to: day) else { return nil }
            let count = completedWork.filter { $0.date >= day && $0.date < next }.count
            return DayBucket(label: formatter.string(from: day), count: count, isToday: offset == 0)
        }
    }

    /// Heat map: day-of-week (0=Sun..6=Sat) × hour (0..23) → count
    private var heatMapData: [[Int]] {
        var grid = Array(repeating: Array(repeating: 0, count: 24), count: 7)
        let cal = Calendar.current
        for session in completedWork {
            let weekday = cal.component(.weekday, from: session.date) - 1  // 0=Sun
            let hour    = cal.component(.hour, from: session.date)
            grid[weekday][hour] += 1
        }
        return grid
    }

    private var peakHour: Int? {
        let flat = heatMapData.flatMap { $0 }
        guard let max = flat.max(), max > 0 else { return nil }
        let idx = flat.firstIndex(of: max) ?? 0
        return idx % 24
    }

    private var peakDay: Int? {
        let dailyTotals = heatMapData.map { $0.reduce(0, +) }
        guard let max = dailyTotals.max(), max > 0 else { return nil }
        return dailyTotals.firstIndex(of: max)
    }

    private let weekdayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Spacing.md) {
                        // Weekly goal
                        weeklyGoalCard
                            .padding(.horizontal, DS.Spacing.lg)
                            .padding(.top, DS.Spacing.md)

                        // Weekly bar chart
                        weeklyBarChart
                            .padding(.horizontal, DS.Spacing.lg)

                        // Heat map (Pro)
                        if storeKit.isPremium {
                            heatMapCard
                                .padding(.horizontal, DS.Spacing.lg)

                            peakInsightsCard
                                .padding(.horizontal, DS.Spacing.lg)
                        } else {
                            proHeatMapUpsell
                                .padding(.horizontal, DS.Spacing.lg)
                        }

                        // All-time stats
                        allTimeCard
                            .padding(.horizontal, DS.Spacing.lg)

                        Spacer(minLength: DS.Spacing.xxl)
                    }
                }
            }
            .navigationTitle("Analytics")
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingPaywall) { PaywallView() }
    }

    // MARK: - Weekly Goal

    private var weeklyGoalCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack {
                Text("Weekly focus")
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textSecondary)
                Spacer()
                Text("\(formatMinutes(weeklyMinutes)) / \(formatMinutes(weeklyGoalMinutes))")
                    .font(DS.Typography.caption)
                    .foregroundStyle(DS.Colors.focus)
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(DS.Colors.cardBorder)
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            weeklyGoalProgress >= 1.0
                                ? DS.Colors.shortBreak
                                : DS.Colors.focus
                        )
                        .frame(width: geo.size.width * weeklyGoalProgress, height: 5)
                        .animation(.easeOut(duration: 0.8), value: weeklyGoalProgress)
                        .softGlow(DS.Colors.focus, intensity: 0.4)
                }
            }
            .frame(height: 5)

            Text(weeklyGoalProgress >= 1.0 ? "Goal reached!" : "\(Int(weeklyGoalProgress * 100))% of weekly goal")
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textTertiary)
        }
        .zenCard()
    }

    // MARK: - Weekly Bar Chart

    private var weeklyBarChart: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("This week")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)

            Chart(weeklyBarData) { bucket in
                BarMark(
                    x: .value("Day", bucket.label),
                    y: .value("Sessions", bucket.count)
                )
                .foregroundStyle(bucket.isToday ? DS.Colors.focus : DS.Colors.focus.opacity(0.4))
                .cornerRadius(5)
                .annotation(position: .top) {
                    if bucket.count > 0 {
                        Text("\(bucket.count)")
                            .font(DS.Typography.caption2)
                            .foregroundStyle(DS.Colors.textTertiary)
                    }
                }
            }
            .frame(height: 140)
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .foregroundStyle(DS.Colors.textTertiary)
                        .font(DS.Typography.caption2)
                }
            }
            .chartYAxis(.hidden)
            .chartPlotStyle { plot in
                plot.background(DS.Colors.cardBg)
            }
        }
        .zenCard()
    }

    // MARK: - Heat Map

    private var heatMapCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("Focus heat map")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)
            Text("When you do your best work")
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textTertiary)

            // Hour labels (every 3h)
            HStack(spacing: 0) {
                Text("")
                    .font(DS.Typography.caption2)
                    .frame(width: 30)
                ForEach(Array(stride(from: 0, through: 23, by: 3)), id: \.self) { h in
                    Text("\(h)")
                        .font(DS.Typography.caption2)
                        .foregroundStyle(DS.Colors.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 2)

            // Grid
            let maxVal = heatMapData.flatMap { $0 }.max() ?? 1

            ForEach(0..<7, id: \.self) { day in
                HStack(spacing: 2) {
                    Text(weekdayNames[day])
                        .font(DS.Typography.caption2)
                        .foregroundStyle(DS.Colors.textTertiary)
                        .frame(width: 28, alignment: .trailing)
                    ForEach(Array(stride(from: 0, through: 23, by: 1)), id: \.self) { hour in
                        let count = heatMapData[day][hour]
                        let intensity = maxVal > 0 ? Double(count) / Double(maxVal) : 0
                        RoundedRectangle(cornerRadius: 2)
                            .fill(heatCellColor(intensity: intensity))
                            .frame(maxWidth: .infinity)
                            .frame(height: 14)
                    }
                }
            }

            // Legend
            HStack(spacing: DS.Spacing.xs) {
                Text("Less")
                    .font(DS.Typography.caption2)
                    .foregroundStyle(DS.Colors.textTertiary)
                ForEach([0.1, 0.3, 0.6, 0.85, 1.0], id: \.self) { v in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(heatCellColor(intensity: v))
                        .frame(width: 14, height: 14)
                }
                Text("More")
                    .font(DS.Typography.caption2)
                    .foregroundStyle(DS.Colors.textTertiary)
            }
            .padding(.top, DS.Spacing.xs)
        }
        .zenCard()
    }

    private func heatCellColor(intensity: Double) -> Color {
        if intensity <= 0 { return DS.Colors.cardBorder }
        return DS.Colors.focus.opacity(0.15 + intensity * 0.85)
    }

    // MARK: - Peak Insights

    private var peakInsightsCard: some View {
        HStack(spacing: DS.Spacing.sm) {
            if let hour = peakHour {
                insightTile(
                    icon: "clock",
                    title: "Peak hour",
                    value: formatHour(hour)
                )
            }
            if let day = peakDay {
                insightTile(
                    icon: "calendar",
                    title: "Peak day",
                    value: weekdayNames[day]
                )
            }
        }
    }

    private func insightTile(icon: String, title: String, value: String) -> some View {
        VStack(spacing: DS.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(DS.Colors.focus)
            Text(value)
                .font(DS.Typography.title3)
                .foregroundStyle(DS.Colors.textPrimary)
            Text(title)
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Spacing.md)
        .zenCard()
    }

    // MARK: - Pro Upsell

    private var proHeatMapUpsell: some View {
        Button { showingPaywall = true } label: {
            VStack(spacing: DS.Spacing.sm) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 32, weight: .ultraLight))
                    .foregroundStyle(DS.Colors.focus.opacity(0.6))
                Text("Focus heat map")
                    .font(DS.Typography.title3)
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("See your peak productivity windows\nand identify your best focus hours")
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                Text("Unlock with Pro")
                    .font(DS.Typography.footnote)
                    .foregroundStyle(DS.Colors.focus)
                    .padding(.horizontal, DS.Spacing.lg)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(DS.Colors.focus.opacity(0.12))
                    .cornerRadius(DS.Radius.pill)
                    .padding(.top, DS.Spacing.xs)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, DS.Spacing.xl)
        }
        .buttonStyle(.plain)
        .zenCard()
    }

    // MARK: - All-Time

    private var allTimeCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("All time")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)

            HStack(spacing: DS.Spacing.sm) {
                allTimeStat(value: "\(completedWork.count)", label: "Sessions")
                allTimeStat(value: formatMinutes(completedWork.reduce(0) { $0 + $1.durationMinutes }), label: "Focus time")
                allTimeStat(value: "\(currentStreak)", label: "Day streak")
            }
        }
        .zenCard()
    }

    private func allTimeStat(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(DS.Typography.title3)
                .foregroundStyle(DS.Colors.textPrimary)
                .monospacedDigit()
            Text(label)
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Streak

    private var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var check = cal.startOfDay(for: Date())
        for _ in 0..<365 {
            guard let end = cal.date(byAdding: .day, value: 1, to: check) else { break }
            if completedWork.contains(where: { $0.date >= check && $0.date < end }) {
                streak += 1
                guard let prev = cal.date(byAdding: .day, value: -1, to: check) else { break }
                check = prev
            } else { break }
        }
        return streak
    }

    // MARK: - Formatters

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes >= 60 {
            let h = minutes / 60
            let m = minutes % 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(minutes)m"
    }

    private func formatHour(_ hour: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        var components = DateComponents()
        components.hour = hour
        components.minute = 0
        let date = Calendar.current.date(from: components) ?? Date()
        return formatter.string(from: date)
    }
}

// MARK: - Supporting Models

struct DayBucket: Identifiable {
    let id = UUID()
    let label: String
    let count: Int
    let isToday: Bool
}
