import SwiftUI
import SwiftData
import Charts

// MARK: - Insights View
// Weekly completion stats, Swift Charts bar chart, best streaks.

struct InsightsView: View {
    @Query(sort: \Habit.sortOrder) private var habits: [Habit]

    private let calendar = Calendar.current

    // Last 7 days
    private var last7Days: [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: Date())) }
            .reversed()
    }

    struct DayData: Identifiable {
        var id: Date { date }
        let date: Date
        let label: String
        let completionRate: Double
        let count: Int
        let total: Int
    }

    private var weekData: [DayData] {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEE"
        return last7Days.map { date in
            let scheduled = habits.filter { $0.isScheduled(on: date) }
            let completed = scheduled.filter { $0.isCompleted(on: date) }.count
            let rate: Double = scheduled.isEmpty ? 0 : Double(completed) / Double(scheduled.count)
            return DayData(
                date: date,
                label: fmt.string(from: date),
                completionRate: rate,
                count: completed,
                total: scheduled.count
            )
        }
    }

    // Overall completion rate (last 30 days)
    private var overallRate: Double {
        guard !habits.isEmpty else { return 0 }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var scheduled = 0, completed = 0
        for offset in 0..<30 {
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            for h in habits where h.isScheduled(on: d) {
                scheduled += 1
                if h.isCompleted(on: d) { completed += 1 }
            }
        }
        return scheduled > 0 ? Double(completed) / Double(scheduled) : 0
    }

    private var bestDay: String {
        guard let best = weekData.max(by: { $0.completionRate < $1.completionRate }),
              best.completionRate > 0 else { return "—" }
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE"
        return fmt.string(from: best.date)
    }

    private var mostConsistentHabit: Habit? {
        habits.max(by: { $0.completionRate() < $1.completionRate() })
    }

    private var needsAttentionHabit: Habit? {
        habits.filter { $0.currentStreak == 0 }
              .min(by: { $0.completionRate() > $1.completionRate() })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.lg) {
                    // ── Stats overview ──────────────────────────────
                    statsCards
                        .padding(.horizontal, DS.Spacing.md)

                    // ── Weekly chart ────────────────────────────────
                    weeklyChart
                        .padding(.horizontal, DS.Spacing.md)

                    // ── Per-habit breakdown ─────────────────────────
                    habitBreakdown
                        .padding(.horizontal, DS.Spacing.md)

                    Color.clear.frame(height: DS.Spacing.xl)
                }
                .padding(.top, DS.Spacing.sm)
            }
            .background(DS.Colors.background)
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Stats Cards
    private var statsCards: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DS.Spacing.sm) {
            StatCard(
                title: "30-Day Rate",
                value: "\(Int(overallRate * 100))%",
                icon: "chart.line.uptrend.xyaxis",
                color: overallRate >= 0.8 ? DS.Colors.success : DS.Colors.accent
            )
            StatCard(
                title: "Best Day",
                value: bestDay,
                icon: "star.fill",
                color: DS.Colors.warning
            )
            if let best = mostConsistentHabit {
                StatCard(
                    title: "Most Consistent",
                    value: best.name,
                    icon: best.iconName,
                    color: best.color
                )
            }
            if let needs = needsAttentionHabit {
                StatCard(
                    title: "Needs Attention",
                    value: needs.name,
                    icon: needs.iconName,
                    color: DS.Colors.warning
                )
            }
        }
    }

    // MARK: - Weekly Chart
    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("This Week")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DS.Colors.textSecondary)

            Chart {
                ForEach(weekData) { day in
                    BarMark(
                        x: .value("Day", day.label),
                        y: .value("Completion", day.completionRate * 100)
                    )
                    .foregroundStyle(
                        day.completionRate == 1
                        ? AnyShapeStyle(DS.Colors.success)
                        : AnyShapeStyle(DS.Colors.accent.opacity(0.7 + day.completionRate * 0.3))
                    )
                    .cornerRadius(6)
                    .annotation(position: .top) {
                        if day.total > 0 {
                            Text("\(day.count)/\(day.total)")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(DS.Colors.textMuted)
                        }
                    }
                }
            }
            .frame(height: 160)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(DS.Colors.border)
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("\(Int(v))%")
                                .font(.system(size: 10))
                                .foregroundStyle(DS.Colors.textMuted)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel {
                        if let s = value.as(String.self) {
                            Text(s)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    }
                }
            }
            .chartYScale(domain: 0...100)
        }
        .card()
    }

    // MARK: - Habit Breakdown
    private var habitBreakdown: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("All Habits")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DS.Colors.textSecondary)

            if habits.isEmpty {
                Text("No habits tracked yet.")
                    .font(.system(size: 14))
                    .foregroundStyle(DS.Colors.textMuted)
                    .padding()
            } else {
                VStack(spacing: DS.Spacing.sm) {
                    ForEach(habits.sorted { $0.completionRate() > $1.completionRate() }) { habit in
                        HabitInsightRow(habit: habit)
                    }
                }
            }
        }
        .card()
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
            }
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Colors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .padding(DS.Spacing.md)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }
}

// MARK: - Habit Insight Row
struct HabitInsightRow: View {
    let habit: Habit

    private var rate: Double { habit.completionRate() }

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            Image(systemName: habit.iconName)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(habit.color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(habit.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Spacer()
                    Text("\(Int(rate * 100))%")
                        .font(DS.Typography.streakSmall)
                        .foregroundStyle(rate >= 0.8 ? DS.Colors.success : DS.Colors.textSecondary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(DS.Colors.border).frame(height: 4)
                        Capsule()
                            .fill(rate >= 0.8 ? DS.Colors.success : habit.color)
                            .frame(width: geo.size.width * rate, height: 4)
                            .animation(.spring(response: 0.5), value: rate)
                    }
                }
                .frame(height: 4)
            }

            // Streak
            HStack(spacing: 2) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(habit.currentStreak > 0 ? DS.Colors.warning : DS.Colors.textMuted)
                Text("\(habit.currentStreak)")
                    .font(DS.Typography.streakSmall)
                    .foregroundStyle(habit.currentStreak > 0 ? DS.Colors.warning : DS.Colors.textMuted)
                    .contentTransition(.numericText())
            }
        }
    }
}
