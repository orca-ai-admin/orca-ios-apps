import Foundation
import SwiftData

@Model
final class UserProfile {
    var name: String
    var dailyGoalOz: Double
    var weightLbs: Double           // for automatic goal calculation
    var reminderStartHour: Int      // e.g., 8 = 8am
    var reminderEndHour: Int        // e.g., 22 = 10pm
    var reminderIntervalHours: Int
    var isPro: Bool
    var onboardingCompleted: Bool

    init(
        name: String = "",
        dailyGoalOz: Double = 64,
        weightLbs: Double = 150,
        reminderStartHour: Int = 8,
        reminderEndHour: Int = 22,
        reminderIntervalHours: Int = 2,
        isPro: Bool = false,
        onboardingCompleted: Bool = false
    ) {
        self.name = name
        self.dailyGoalOz = dailyGoalOz
        self.weightLbs = weightLbs
        self.reminderStartHour = reminderStartHour
        self.reminderEndHour = reminderEndHour
        self.reminderIntervalHours = reminderIntervalHours
        self.isPro = isPro
        self.onboardingCompleted = onboardingCompleted
    }

    /// Recommended daily oz = weight (lbs) / 2
    static func recommendedGoalOz(weightLbs: Double) -> Double {
        max(32, min(128, weightLbs / 2))
    }
}
