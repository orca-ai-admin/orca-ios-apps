import SwiftUI

enum Mood: String, CaseIterable, Codable {
    case amazing  = "amazing"
    case good     = "good"
    case okay     = "okay"
    case low      = "low"
    case rough    = "rough"

    var emoji: String {
        switch self {
        case .amazing: "🤩"
        case .good:    "😊"
        case .okay:    "😌"
        case .low:     "😔"
        case .rough:   "😢"
        }
    }

    var label: String {
        switch self {
        case .amazing: "Amazing"
        case .good:    "Good"
        case .okay:    "Okay"
        case .low:     "Low"
        case .rough:   "Rough"
        }
    }

    // Golden hour palette for mood
    var color: Color {
        switch self {
        case .amazing: DS.Colors.gold
        case .good:    DS.Colors.green
        case .okay:    DS.Colors.amber.opacity(0.85)
        case .low:     DS.Colors.cream.opacity(0.5)
        case .rough:   DS.Colors.rose
        }
    }

    var numericValue: Double {
        switch self {
        case .amazing: 5
        case .good:    4
        case .okay:    3
        case .low:     2
        case .rough:   1
        }
    }
}
