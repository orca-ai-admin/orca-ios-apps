import Foundation
import Observation

@MainActor
@Observable
final class HistoryViewModel {
    var weeklyData: [DayIntake] = []
    var weeklyGoalDays: Int = 0
    var weeklyAverage: Double = 0
    var currentStreak: Int = 0

    func refresh(entries: [WaterEntry], goalOz: Double) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        weeklyData = (0..<7).compactMap { offset -> DayIntake? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let total = entries
                .filter { calendar.startOfDay(for: $0.date) == day }
                .reduce(0) { $0 + $1.hydratedOz }
            return DayIntake(date: day, totalOz: total, goalOz: goalOz)
        }.reversed()

        weeklyGoalDays = weeklyData.filter { $0.goalMet }.count
        weeklyAverage = weeklyData.isEmpty ? 0 : weeklyData.reduce(0) { $0 + $1.totalOz } / Double(weeklyData.count)

        computeStreak(entries: entries, goalOz: goalOz)
    }

    private func computeStreak(entries: [WaterEntry], goalOz: Double) {
        let calendar = Calendar.current
        var dailyTotals: [Date: Double] = [:]
        for entry in entries {
            let day = calendar.startOfDay(for: entry.date)
            dailyTotals[day, default: 0] += entry.hydratedOz
        }

        let today = calendar.startOfDay(for: .now)
        let todayTotal = dailyTotals[today] ?? 0
        var checkDate = todayTotal >= goalOz
            ? today
            : (calendar.date(byAdding: .day, value: -1, to: today) ?? today)

        var count = 0
        while let total = dailyTotals[checkDate], total >= goalOz {
            count += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        currentStreak = count
    }
}

struct DayIntake: Identifiable {
    let id = UUID()
    let date: Date
    let totalOz: Double
    let goalOz: Double

    var label: String { Self.dayFormatter.string(from: date) }
    var goalMet: Bool { totalOz >= goalOz }

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter(); f.dateFormat = "EEE"; return f
    }()
}
