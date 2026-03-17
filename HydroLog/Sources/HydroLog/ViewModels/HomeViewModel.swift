import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    var todayEntries: [WaterEntry] = []
    var dailyGoalOz: Double = 64
    var userName: String = ""
    var streak: Int = 0

    // Raw sum of all today's logged oz
    var todayTotalOz: Double {
        todayEntries.reduce(0) { $0 + $1.amount }
    }

    // Effective hydration oz (accounting for beverage type multiplier)
    var todayHydratedOz: Double {
        todayEntries.reduce(0) { $0 + $1.hydratedOz }
    }

    var progressFraction: Double {
        guard dailyGoalOz > 0 else { return 0 }
        return min(todayHydratedOz / dailyGoalOz, 1.0)
    }

    var goalMet: Bool { todayHydratedOz >= dailyGoalOz }

    var progressPercentage: Int { Int(progressFraction * 100) }

    func refreshFromEntries(_ entries: [WaterEntry], profile: UserProfile?) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        todayEntries = entries
            .filter { calendar.startOfDay(for: $0.date) == today }
            .sorted { $0.date > $1.date }

        if let profile {
            dailyGoalOz = profile.dailyGoalOz
            userName = profile.name
        }

        computeStreak(entries: entries, goalOz: dailyGoalOz)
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

        var checkDate: Date
        if todayTotal >= goalOz {
            checkDate = today
        } else {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else {
                streak = 0
                return
            }
            checkDate = yesterday
        }

        var count = 0
        while true {
            let total = dailyTotals[checkDate] ?? 0
            if total >= goalOz {
                count += 1
                guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else {
                break
            }
        }
        streak = count
    }
}

/// Lightweight value type used in view layer (no SwiftData dependency)
struct WaterEntryData: Identifiable {
    let id: UUID
    let amount: Double
    let date: Date
    let beverageTypeRaw: String

    var beverageType: BeverageType {
        BeverageType(rawValue: beverageTypeRaw) ?? .water
    }
    var hydratedOz: Double {
        amount * beverageType.hydrationMultiplier
    }
}
