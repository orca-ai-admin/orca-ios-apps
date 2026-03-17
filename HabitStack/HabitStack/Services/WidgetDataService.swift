import Foundation
import WidgetKit

// WidgetHabitData and WidgetPayload are defined in Shared/WidgetShared.swift

// MARK: - Update widget from SwiftData habits
func updateWidgetData(habits: [Habit]) {
    let cal   = Calendar.current
    let today = cal.startOfDay(for: Date())
    let weeks = DS.Graph.weeks
    let cells = weeks * 7

    // Build intensity grid (15 weeks, newest = last cell)
    var intensities = [Double](repeating: 0, count: cells)
    let weekday   = cal.component(.weekday, from: today) - 1 // 0=Sun
    guard let gridStart = cal.date(
        byAdding: .day,
        value: -(cells - 1 + weekday),
        to: today
    ) else { return }

    for i in 0..<cells {
        guard let date = cal.date(byAdding: .day, value: i, to: gridStart),
              date <= today else { continue }
        let scheduled = habits.filter { $0.isScheduled(on: date) }
        guard !scheduled.isEmpty else { continue }
        let completed = scheduled.filter { $0.isCompleted(on: date) }.count
        intensities[i] = Double(completed) / Double(scheduled.count)
    }

    let widgetHabits = habits.prefix(4).map { h in
        WidgetHabitData(
            name:        h.name,
            iconName:    h.iconName,
            colorHex:    h.colorHex,
            isCompleted: h.isCompletedToday,
            streak:      h.currentStreak
        )
    }

    let payload = WidgetPayload(habits: Array(widgetHabits), graphIntensities: intensities)
    payload.save()
    WidgetCenter.shared.reloadAllTimelines()
}
