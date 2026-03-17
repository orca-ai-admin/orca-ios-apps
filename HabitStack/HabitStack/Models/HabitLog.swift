import Foundation
import SwiftData

@Model
final class HabitLog {
    var id: UUID
    var completedAt: Date       // timestamp of completion
    var dayKey: String          // "yyyy-MM-dd" for fast grouping

    // inverse of Habit.logs
    var habit: Habit?

    init(habit: Habit, at date: Date = Date()) {
        self.id          = UUID()
        self.completedAt = date
        self.dayKey      = Self.key(for: date)
        self.habit       = habit
    }

    static func key(for date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }
}
