import Foundation
import SwiftData
import SwiftUI

// MARK: - HabitFrequency
enum HabitFrequency: String, Codable, CaseIterable {
    case daily    = "Daily"
    case weekdays = "Weekdays"
    case custom   = "Custom"

    var displayName: String { rawValue }
}

// MARK: - Habit Model
@Model
final class Habit {
    var id: UUID
    var name: String
    var iconName: String        // SF Symbol name
    var colorHex: String
    var frequencyRaw: String    // HabitFrequency.rawValue
    var customDaysData: Data    // JSON-encoded [Int], 0=Sun…6=Sat
    var reminderTime: Date?
    var createdAt: Date
    var sortOrder: Int          // global sort order
    var chainOrder: Int         // position within chain

    var chain: HabitChain?      // nil = standalone habit

    @Relationship(deleteRule: .cascade, inverse: \HabitLog.habit)
    var logs: [HabitLog]

    // MARK: - Computed
    var frequency: HabitFrequency {
        get { HabitFrequency(rawValue: frequencyRaw) ?? .daily }
        set { frequencyRaw = newValue.rawValue }
    }

    var customDays: [Int] {
        get { (try? JSONDecoder().decode([Int].self, from: customDaysData)) ?? [] }
        set { customDaysData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var color: Color { Color(hex: colorHex) }

    // MARK: - Scheduling
    func isScheduled(on date: Date) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: date) - 1 // 0=Sun
        switch frequency {
        case .daily:    return true
        case .weekdays: return weekday >= 1 && weekday <= 5
        case .custom:   return customDays.contains(weekday)
        }
    }

    // MARK: - Completion Check
    func isCompleted(on date: Date) -> Bool {
        let key = HabitLog.key(for: date)
        return logs.contains { $0.dayKey == key }
    }

    var isCompletedToday: Bool { isCompleted(on: Date()) }

    // MARK: - Streak
    var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var date   = cal.startOfDay(for: Date())

        for _ in 0..<400 {
            if isScheduled(on: date) {
                if isCompleted(on: date) {
                    streak += 1
                } else if !cal.isDateInToday(date) {
                    // Unfinished scheduled past day — streak is broken
                    break
                }
                // Today not yet completed — don't count, but don't break either
            }
            guard let prev = cal.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return streak
    }

    var bestStreak: Int {
        guard !logs.isEmpty else { return 0 }
        let cal = Calendar.current
        let sortedLogs = logs.sorted { $0.completedAt < $1.completedAt }
        guard let first = sortedLogs.first else { return 0 }

        var maxStreak     = 0
        var currentCount  = 0
        var date          = cal.startOfDay(for: first.completedAt)
        let today         = cal.startOfDay(for: Date())

        while date <= today {
            if isScheduled(on: date) {
                if isCompleted(on: date) {
                    currentCount += 1
                    maxStreak = max(maxStreak, currentCount)
                } else if !cal.isDateInToday(date) {
                    currentCount = 0
                }
            }
            guard let next = cal.date(byAdding: .day, value: 1, to: date) else { break }
            date = next
        }
        return maxStreak
    }

    // MARK: - Stats
    /// Completion rate over last N days (scheduled days only)
    func completionRate(days: Int = 30) -> Double {
        let cal    = Calendar.current
        let today  = cal.startOfDay(for: Date())
        var scheduled = 0
        var completed = 0
        for offset in 0..<days {
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            if isScheduled(on: d) {
                scheduled += 1
                if isCompleted(on: d) { completed += 1 }
            }
        }
        guard scheduled > 0 else { return 0 }
        return Double(completed) / Double(scheduled)
    }

    // MARK: - Init
    init(
        name: String,
        iconName: String     = "star.fill",
        colorHex: String     = "3B82F6",
        frequency: HabitFrequency = .daily,
        customDays: [Int]    = [],
        reminderTime: Date?  = nil,
        sortOrder: Int       = 0
    ) {
        self.id              = UUID()
        self.name            = name
        self.iconName        = iconName
        self.colorHex        = colorHex
        self.frequencyRaw    = frequency.rawValue
        self.customDaysData  = (try? JSONEncoder().encode(customDays)) ?? Data()
        self.reminderTime    = reminderTime
        self.createdAt       = Date()
        self.sortOrder       = sortOrder
        self.chainOrder      = 0
        self.logs            = []
    }
}
