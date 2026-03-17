import SwiftUI
import SwiftData

// MARK: - Contribution Graph
// The hero feature. 15-week grid, GitHub contribution graph aesthetic.
// Shows daily habit completion intensity. Beautiful. Screenshotworthy.

struct ContributionGraphView: View {
    let habits: [Habit]

    private let weeks  = DS.Graph.weeks   // 15
    private let days   = 7
    private let cell   = DS.Graph.cellSize
    private let gap    = DS.Graph.cellSpacing
    private let radius = DS.Graph.cellRadius

    // Pre-computed intensity grid — [week][day], week 0 = oldest
    private var grid: [[Double]] {
        let cal   = Calendar.current
        let today = cal.startOfDay(for: Date())
        // Start on the Sunday of (15 weeks ago) so columns are aligned Sun-Sat
        let totalDays = weeks * days
        let weekday   = cal.component(.weekday, from: today) - 1 // 0=Sun
        guard let gridStart = cal.date(byAdding: .day,
                                       value: -(totalDays - 1 + weekday),
                                       to: today) else { return [] }

        var result = [[Double]](
            repeating: [Double](repeating: 0, count: days),
            count: weeks
        )

        for w in 0..<weeks {
            for d in 0..<days {
                let dayIndex = w * days + d
                guard let date = cal.date(byAdding: .day, value: dayIndex, to: gridStart),
                      date <= today else { continue }

                let scheduled = habits.filter { $0.isScheduled(on: date) }
                guard !scheduled.isEmpty else { continue }
                let completed = scheduled.filter { $0.isCompleted(on: date) }.count
                result[w][d] = Double(completed) / Double(scheduled.count)
            }
        }
        return result
    }

    // Day labels: S M T W T F S
    private let dayLabels = ["S","M","T","W","T","F","S"]

    // Week labels: every ~3 weeks show month abbreviation
    private var monthLabels: [(week: Int, label: String)] {
        let cal   = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totalDays = weeks * days
        let weekday   = cal.component(.weekday, from: today) - 1
        guard let gridStart = cal.date(byAdding: .day,
                                       value: -(totalDays - 1 + weekday),
                                       to: today) else { return [] }

        var labels: [(Int, String)] = []
        var lastMonth = -1
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM"

        for w in 0..<weeks {
            guard let weekStart = cal.date(byAdding: .day, value: w * 7, to: gridStart) else { continue }
            let month = cal.component(.month, from: weekStart)
            if month != lastMonth {
                labels.append((w, fmt.string(from: weekStart)))
                lastMonth = month
            }
        }
        return labels
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            // Section header
            HStack {
                Text("Activity")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DS.Colors.textSecondary)
                Spacer()
                // Legend
                HStack(spacing: 4) {
                    Text("Less")
                        .font(.system(size: 10))
                        .foregroundStyle(DS.Colors.textMuted)
                    ForEach([DS.Colors.graph0, DS.Colors.graph1, DS.Colors.graph2, DS.Colors.graph3, DS.Colors.graph4], id: \.self) { color in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(color)
                            .frame(width: 8, height: 8)
                    }
                    Text("More")
                        .font(.system(size: 10))
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }

            // Month labels row
            monthLabelsRow

            // Graph grid
            HStack(spacing: gap) {
                // Day-of-week labels
                VStack(spacing: gap) {
                    ForEach(Array(dayLabels.enumerated()), id: \.0) { i, label in
                        // Show every other label to avoid crowding
                        Text(i % 2 == 1 ? label : "")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(DS.Colors.textMuted)
                            .frame(width: 10, height: cell)
                    }
                }

                // Contribution columns
                HStack(spacing: gap) {
                    ForEach(0..<weeks, id: \.self) { w in
                        VStack(spacing: gap) {
                            ForEach(0..<days, id: \.self) { d in
                                let intensity = safeIntensity(w: w, d: d)
                                GraphCell(intensity: intensity, isToday: isCellToday(w: w, d: d))
                                    .frame(width: cell, height: cell)
                            }
                        }
                    }
                }
            }
        }
        .padding(DS.Spacing.md)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }

    // MARK: - Month labels row
    private var monthLabelsRow: some View {
        let columnWidth = cell + gap
        let leftOffset: CGFloat = 10 + gap // day label width + gap

        return ZStack(alignment: .leading) {
            // invisible spacer to set height
            Color.clear.frame(height: 12)

            ForEach(monthLabels, id: \.week) { item in
                Text(item.label)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(DS.Colors.textMuted)
                    .offset(x: leftOffset + CGFloat(item.week) * columnWidth)
            }
        }
    }

    // MARK: - Helpers
    private func safeIntensity(w: Int, d: Int) -> Double {
        guard w < grid.count, d < (grid.first?.count ?? 0) else { return 0 }
        return grid[w][d]
    }

    private func isCellToday(w: Int, d: Int) -> Bool {
        let cal   = Calendar.current
        let today = cal.startOfDay(for: Date())
        let totalDays = weeks * days
        let weekday   = cal.component(.weekday, from: today) - 1
        guard let gridStart = cal.date(byAdding: .day,
                                       value: -(totalDays - 1 + weekday),
                                       to: today),
              let cellDate = cal.date(byAdding: .day, value: w * days + d, to: gridStart)
        else { return false }
        return cal.isDateInToday(cellDate)
    }
}

// MARK: - Individual Graph Cell
struct GraphCell: View {
    let intensity: Double
    let isToday: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: DS.Graph.cellRadius)
            .fill(DS.Colors.graphColor(intensity: intensity))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Graph.cellRadius)
                    .stroke(
                        isToday ? DS.Colors.accent : Color.clear,
                        lineWidth: isToday ? 1.5 : 0
                    )
            )
    }
}

// MARK: - Mini version for widget-style use
struct MiniContributionGraph: View {
    let intensities: [Double] // flat array, 15*7

    private let weeks = DS.Graph.weeks
    private let days  = 7
    private let cell: CGFloat = 7
    private let gap:  CGFloat = 2

    var body: some View {
        HStack(spacing: gap) {
            ForEach(0..<weeks, id: \.self) { w in
                VStack(spacing: gap) {
                    ForEach(0..<days, id: \.self) { d in
                        let idx = w * days + d
                        let intensity = idx < intensities.count ? intensities[idx] : 0
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(DS.Colors.graphColor(intensity: intensity))
                            .frame(width: cell, height: cell)
                    }
                }
            }
        }
    }
}
