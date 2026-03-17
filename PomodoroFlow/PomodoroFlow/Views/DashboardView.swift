// DashboardView.swift — PomodoroFlow
// Today's focus stats: total time, sessions, focus score, mini bar chart
import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Query(sort: \PomodoroSession.date, order: .reverse) private var allSessions: [PomodoroSession]
    @State private var storeKit = StoreKitManager.shared
    @State private var showingPaywall = false

    // MARK: - Computed

    private var todaySessions: [PomodoroSession] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        return allSessions.filter { $0.date >= start && $0.sessionType == .work }
    }

    private var completedToday: [PomodoroSession] {
        todaySessions.filter { $0.completed && !$0.interrupted }
    }

    private var totalFocusMinutesToday: Int {
        completedToday.reduce(0) { $0 + $1.durationMinutes }
    }

    /// Focus score: ratio of completed vs started sessions today, 0–100
    private var focusScore: Int {
        guard !todaySessions.isEmpty else { return 0 }
        let score = Double(completedToday.count) / Double(todaySessions.count) * 100
        return Int(score.rounded())
    }

    private var focusScoreColor: Color {
        switch focusScore {
        case 0..<40:    return DS.Colors.longBreak
        case 40..<70:   return DS.Colors.shortBreak.opacity(0.8)
        default:        return DS.Colors.focus
        }
    }

    private var focusScoreLabel: String {
        switch focusScore {
        case 0:          return "No sessions yet"
        case 1..<60:     return "Getting started"
        case 60..<80:    return "Good focus"
        case 80..<95:    return "Strong focus"
        default:         return "Peak flow"
        }
    }

    /// Today's sessions bucketed by hour for mini bar chart
    private var hourlyBuckets: [HourBucket] {
        let cal = Calendar.current
        var buckets: [Int: Int] = [:]
        for s in completedToday {
            let hour = cal.component(.hour, from: s.date)
            buckets[hour, default: 0] += 1
        }
        return buckets.map { HourBucket(hour: $0.key, count: $0.value) }.sorted { $0.hour < $1.hour }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                if todaySessions.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: DS.Spacing.md) {
                            // Top stats row
                            statsRow
                                .padding(.horizontal, DS.Spacing.lg)
                                .padding(.top, DS.Spacing.md)

                            // Focus score card
                            focusScoreCard
                                .padding(.horizontal, DS.Spacing.lg)

                            // Today's session bar chart
                            if !hourlyBuckets.isEmpty {
                                todayBarChart
                                    .padding(.horizontal, DS.Spacing.lg)
                            }

                            // Task breakdown (Pro)
                            if storeKit.isPremium {
                                taskBreakdown
                                    .padding(.horizontal, DS.Spacing.lg)
                            } else {
                                proUpsell
                                    .padding(.horizontal, DS.Spacing.lg)
                            }

                            Spacer(minLength: DS.Spacing.xxl)
                        }
                    }
                }
            }
            .navigationTitle("Today")
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingPaywall) { PaywallView() }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: DS.Spacing.sm) {
            statTile(
                value: "\(completedToday.count)",
                label: "Sessions",
                color: DS.Colors.focus,
                icon: "checkmark.circle"
            )
            statTile(
                value: formatMinutes(totalFocusMinutesToday),
                label: "Focus time",
                color: DS.Colors.shortBreak,
                icon: "clock"
            )
            statTile(
                value: "\(focusScore)%",
                label: "Score",
                color: focusScoreColor,
                icon: "chart.line.uptrend.xyaxis"
            )
        }
    }

    private func statTile(value: String, label: String, color: Color, icon: String) -> some View {
        VStack(spacing: DS.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundStyle(color)
            Text(value)
                .font(DS.Typography.title2)
                .foregroundStyle(DS.Colors.textPrimary)
                .monospacedDigit()
            Text(label)
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Spacing.md)
        .background(DS.Colors.cardBg)
        .cornerRadius(DS.Radius.lg)
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(DS.Colors.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - Focus Score

    private var focusScoreCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack {
                Text("Focus Score")
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textSecondary)
                Spacer()
                Text(focusScoreLabel)
                    .font(DS.Typography.caption)
                    .foregroundStyle(focusScoreColor)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                        .fill(DS.Colors.cardBorder)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                        .fill(focusScoreColor)
                        .frame(width: geo.size.width * CGFloat(focusScore) / 100, height: 6)
                        .animation(.easeOut(duration: 0.6), value: focusScore)
                        .softGlow(focusScoreColor, intensity: 0.5)
                }
            }
            .frame(height: 6)

            Text("Based on \(completedToday.count) completed / \(todaySessions.count) started sessions")
                .font(DS.Typography.caption2)
                .foregroundStyle(DS.Colors.textTertiary)
        }
        .zenCard()
    }

    // MARK: - Bar Chart

    private var todayBarChart: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("Today's sessions")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)

            Chart(hourlyBuckets) { bucket in
                BarMark(
                    x: .value("Hour", "\(bucket.hour):00"),
                    y: .value("Sessions", bucket.count)
                )
                .foregroundStyle(DS.Colors.focus.gradient)
                .cornerRadius(4)
            }
            .frame(height: 120)
            .chartXAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(DS.Colors.cardBorder)
                    AxisValueLabel()
                        .foregroundStyle(DS.Colors.textTertiary)
                        .font(DS.Typography.caption2)
                }
            }
            .chartYAxis {
                AxisMarks(values: .automatic) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(DS.Colors.cardBorder)
                    AxisValueLabel()
                        .foregroundStyle(DS.Colors.textTertiary)
                        .font(DS.Typography.caption2)
                }
            }
            .chartPlotStyle { plot in
                plot.background(DS.Colors.cardBg)
            }
        }
        .zenCard()
    }

    // MARK: - Task Breakdown (Pro)

    private var taskBreakdown: some View {
        let groups = Dictionary(grouping: completedToday) { $0.taskLabel.isEmpty ? "Focus Session" : $0.taskLabel }
        let sorted = groups.sorted { $0.value.count > $1.value.count }

        return VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("By task")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)

            ForEach(sorted.prefix(5), id: \.key) { label, sessions in
                HStack {
                    Text(label)
                        .font(DS.Typography.footnote)
                        .foregroundStyle(DS.Colors.textPrimary)
                        .lineLimit(1)
                    Spacer()
                    Text(formatMinutes(sessions.reduce(0) { $0 + $1.durationMinutes }))
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.focus)
                        .monospacedDigit()
                }
                .padding(.vertical, 2)

                if sorted.prefix(5).last?.key != label {
                    Divider()
                        .background(DS.Colors.cardBorder)
                }
            }
        }
        .zenCard()
    }

    // MARK: - Pro upsell

    private var proUpsell: some View {
        Button { showingPaywall = true } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "lock")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(DS.Colors.focus)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Task breakdown")
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("See time per project with Pro")
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textTertiary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(DS.Colors.textTertiary)
            }
        }
        .buttonStyle(.plain)
        .zenCard()
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: DS.Spacing.md) {
            Image(systemName: "sun.horizon")
                .font(.system(size: 48, weight: .ultraLight))
                .foregroundStyle(DS.Colors.focus.opacity(0.5))
            Text("No sessions yet today")
                .font(DS.Typography.title3)
                .foregroundStyle(DS.Colors.textPrimary)
            Text("Complete a focus session\nto see your stats here.")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Helpers

    private func formatMinutes(_ minutes: Int) -> String {
        if minutes >= 60 {
            let h = minutes / 60
            let m = minutes % 60
            return m > 0 ? "\(h)h \(m)m" : "\(h)h"
        }
        return "\(minutes)m"
    }
}

struct HourBucket: Identifiable {
    let id = UUID()
    let hour: Int
    let count: Int
}
