import Foundation
import SwiftData

// MARK: - Beverage Type
enum BeverageType: String, Codable, CaseIterable {
    case water       = "water"
    case coffee      = "coffee"
    case tea         = "tea"
    case juice       = "juice"
    case smoothie    = "smoothie"
    case sportsDrink = "sports_drink"
    case soda        = "soda"

    /// Hydration efficiency (1.0 = pure hydration, <1.0 = partial)
    var hydrationMultiplier: Double {
        switch self {
        case .water:       return 1.00
        case .coffee:      return 0.80   // mild diuretic offset
        case .tea:         return 0.90
        case .juice:       return 0.80
        case .smoothie:    return 0.85
        case .sportsDrink: return 0.90
        case .soda:        return 0.70
        }
    }

    var icon: String {
        switch self {
        case .water:       return "drop.fill"
        case .coffee:      return "cup.and.saucer.fill"
        case .tea:         return "leaf.fill"
        case .juice:       return "wineglass.fill"
        case .smoothie:    return "blender.fill"
        case .sportsDrink: return "bolt.fill"
        case .soda:        return "bubbles.and.sparkles.fill"
        }
    }

    var label: String {
        switch self {
        case .water:       return "Water"
        case .coffee:      return "Coffee"
        case .tea:         return "Tea"
        case .juice:       return "Juice"
        case .smoothie:    return "Smoothie"
        case .sportsDrink: return "Sports"
        case .soda:        return "Soda"
        }
    }

    var tint: String {
        switch self {
        case .water:       return "38BDF8"
        case .coffee:      return "92400E"
        case .tea:         return "84CC16"
        case .juice:       return "F59E0B"
        case .smoothie:    return "A855F7"
        case .sportsDrink: return "FB923C"
        case .soda:        return "EC4899"
        }
    }
}

// MARK: - WaterEntry Model
@Model
final class WaterEntry {
    var id: UUID
    var amount: Double          // raw oz logged
    var date: Date
    var note: String?
    var beverageTypeRaw: String // stored as raw string for SwiftData compat

    init(amount: Double, date: Date = .now, note: String? = nil, beverageType: BeverageType = .water) {
        self.id = UUID()
        self.amount = amount
        self.date = date
        self.note = note
        self.beverageTypeRaw = beverageType.rawValue
    }

    var beverageType: BeverageType {
        get { BeverageType(rawValue: beverageTypeRaw) ?? .water }
        set { beverageTypeRaw = newValue.rawValue }
    }

    /// Oz that count toward hydration goal (adjusted for beverage type)
    var hydratedOz: Double {
        amount * beverageType.hydrationMultiplier
    }
}
