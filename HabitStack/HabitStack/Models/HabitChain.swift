import Foundation
import SwiftData
import SwiftUI

/// A HabitChain is James Clear's "habit stacking" — an ordered sequence of habits
/// that flow one after another. "Morning Stack": wake → bed → meditate → journal.
@Model
final class HabitChain {
    var id: UUID
    var name: String
    var iconName: String        // SF Symbol
    var colorHex: String
    var createdAt: Date
    var sortOrder: Int

    // inverse of Habit.chain
    @Relationship(deleteRule: .nullify, inverse: \Habit.chain)
    var habits: [Habit]

    var color: Color { Color(hex: colorHex) }

    /// Habits sorted by their chainOrder
    var orderedHabits: [Habit] {
        habits.sorted { $0.chainOrder < $1.chainOrder }
    }

    /// How many habits in this chain are completed today
    func completionCount(for date: Date) -> Int {
        habits.filter { $0.isCompleted(on: date) }.count
    }

    /// Completion fraction 0…1 for today
    func completionFraction(for date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completionCount(for: date)) / Double(habits.count)
    }

    init(name: String, iconName: String = "link", colorHex: String = "3B82F6") {
        self.id        = UUID()
        self.name      = name
        self.iconName  = iconName
        self.colorHex  = colorHex
        self.createdAt = Date()
        self.sortOrder = 0
        self.habits    = []
    }
}
