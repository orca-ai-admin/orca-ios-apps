import Foundation
import SwiftData

@Model
final class QuitSession {
    var id: UUID
    var quitDate: Date
    var cigarettesPerDay: Int
    var packPrice: Double
    var packSize: Int
    var motivation: String
    var isActive: Bool
    var longestStreakDays: Int

    @Relationship(deleteRule: .cascade)
    var cravingEntries: [CravingEntry] = []

    @Relationship(deleteRule: .cascade)
    var nrtEntries: [NRTEntry] = []

    init(
        quitDate: Date = Date(),
        cigarettesPerDay: Int = 20,
        packPrice: Double = 10.0,
        packSize: Int = 20,
        motivation: String = "Health",
        isActive: Bool = true,
        longestStreakDays: Int = 0
    ) {
        self.id = UUID()
        self.quitDate = quitDate
        self.cigarettesPerDay = cigarettesPerDay
        self.packPrice = packPrice
        self.packSize = packSize
        self.motivation = motivation
        self.isActive = isActive
        self.longestStreakDays = longestStreakDays
    }

    var currentStreakDays: Int {
        Int(Date().timeIntervalSince(quitDate) / 86400)
    }
}

@Model
final class CravingEntry {
    var id: UUID
    var timestamp: Date
    var intensity: Int
    var trigger: String
    var notes: String?

    init(
        timestamp: Date = Date(),
        intensity: Int = 3,
        trigger: String = "Stress",
        notes: String? = nil
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.intensity = intensity
        self.trigger = trigger
        self.notes = notes
    }
}

@Model
final class NRTEntry {
    var id: UUID
    var timestamp: Date
    var type: String
    var dosageMg: Double
    var notes: String?

    var nrtType: NRTType {
        NRTType(rawValue: type) ?? .patch
    }

    init(
        timestamp: Date = Date(),
        type: NRTType = .patch,
        dosageMg: Double = 14.0,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.type = type.rawValue
        self.dosageMg = dosageMg
        self.notes = notes
    }
}

enum NRTType: String, CaseIterable {
    case patch = "patch"
    case gum = "gum"
    case lozenge = "lozenge"

    var displayName: String {
        switch self {
        case .patch: return "Patch"
        case .gum: return "Gum"
        case .lozenge: return "Lozenge"
        }
    }

    var icon: String {
        switch self {
        case .patch: return "bandage"
        case .gum: return "circle.grid.2x2"
        case .lozenge: return "capsule"
        }
    }
}

struct HealthMilestone: Identifiable {
    let id = UUID()
    let timeInterval: TimeInterval
    let title: String
    let description: String
    let icon: String
    let isProOnly: Bool

    func isAchieved(since quitDate: Date) -> Bool {
        Date().timeIntervalSince(quitDate) >= timeInterval
    }

    func progress(since quitDate: Date) -> Double {
        let elapsed = Date().timeIntervalSince(quitDate)
        return min(elapsed / timeInterval, 1.0)
    }
}

struct HealthMilestones {
    static let all: [HealthMilestone] = [
        HealthMilestone(timeInterval: 20 * 60, title: "Heart Rate Drops", description: "Your heart rate and blood pressure begin to drop.", icon: "heart.fill", isProOnly: false),
        HealthMilestone(timeInterval: 2 * 3600, title: "Nicotine Clearing", description: "Nicotine and carbon monoxide levels in your blood drop by half.", icon: "lungs.fill", isProOnly: false),
        HealthMilestone(timeInterval: 8 * 3600, title: "Oxygen Restored", description: "Blood oxygen levels return to normal. Carbon monoxide eliminated.", icon: "wind", isProOnly: false),
        HealthMilestone(timeInterval: 24 * 3600, title: "24 Hours In", description: "Your risk of a heart attack begins to decrease.", icon: "stethoscope", isProOnly: false),
        HealthMilestone(timeInterval: 48 * 3600, title: "Taste & Smell Return", description: "Nerve endings start to regrow. Food tastes better.", icon: "nose", isProOnly: false),
        HealthMilestone(timeInterval: 72 * 3600, title: "Breathing Easier", description: "Bronchial tubes relax. Breathing is noticeably easier.", icon: "lungs.fill", isProOnly: false),
        HealthMilestone(timeInterval: 14 * 24 * 3600, title: "2 Week Mark", description: "Circulation improves significantly. Walking is easier.", icon: "figure.walk", isProOnly: false),
        HealthMilestone(timeInterval: 30 * 24 * 3600, title: "1 Month Free", description: "Cilia in lungs begin to recover. Coughing and shortness of breath decrease.", icon: "leaf.fill", isProOnly: false),
        HealthMilestone(timeInterval: 90 * 24 * 3600, title: "3 Month Mark", description: "Your lung function has improved by up to 10%.", icon: "figure.run", isProOnly: true),
        HealthMilestone(timeInterval: 180 * 24 * 3600, title: "6 Month Mark", description: "Coughing, sinus congestion, fatigue and shortness of breath decrease dramatically.", icon: "star.fill", isProOnly: true),
        HealthMilestone(timeInterval: 270 * 24 * 3600, title: "9 Month Mark", description: "Lungs are significantly healthier. Energy levels are up.", icon: "bolt.fill", isProOnly: true),
        HealthMilestone(timeInterval: 365 * 24 * 3600, title: "1 Year Smoke-Free!", description: "Risk of coronary heart disease is half that of a smoker's.", icon: "trophy.fill", isProOnly: false),
        HealthMilestone(timeInterval: 3 * 365 * 24 * 3600, title: "3 Years Clean", description: "Risk of heart attack is similar to a non-smoker.", icon: "crown.fill", isProOnly: true),
        HealthMilestone(timeInterval: 5 * 365 * 24 * 3600, title: "5 Year Milestone", description: "Stroke risk reduced to that of a non-smoker.", icon: "brain.head.profile", isProOnly: true),
        HealthMilestone(timeInterval: 10 * 365 * 24 * 3600, title: "10 Years Free", description: "Lung cancer death rate is half that of a smoker.", icon: "rosette", isProOnly: true),
        HealthMilestone(timeInterval: 15 * 365 * 24 * 3600, title: "15 Year Mark", description: "Risk of coronary heart disease is the same as a non-smoker.", icon: "checkmark.seal.fill", isProOnly: true),
    ]

    static func nextMilestone(since quitDate: Date) -> HealthMilestone? {
        let elapsed = Date().timeIntervalSince(quitDate)
        return all.first { $0.timeInterval > elapsed }
    }

    static func achievedMilestones(since quitDate: Date) -> [HealthMilestone] {
        let elapsed = Date().timeIntervalSince(quitDate)
        return all.filter { $0.timeInterval <= elapsed }
    }
}
