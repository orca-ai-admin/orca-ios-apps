import Foundation

// MARK: - Shared widget data model (compiled into both app + widget targets)

struct WidgetHabitData: Codable {
    var name: String
    var iconName: String
    var colorHex: String
    var isCompleted: Bool
    var streak: Int
}

struct WidgetPayload: Codable {
    var habits: [WidgetHabitData]
    var graphIntensities: [Double] // 15*7 = 105 values

    static let suiteName   = "group.com.orcaai.habitstack"
    static let defaultsKey = "habitstack.widgetPayload"

    static var sample: WidgetPayload {
        WidgetPayload(
            habits: [
                WidgetHabitData(name: "Morning Run",  iconName: "figure.run",           colorHex: "10B981", isCompleted: false, streak: 7),
                WidgetHabitData(name: "Meditate",     iconName: "brain.head.profile",   colorHex: "3B82F6", isCompleted: true,  streak: 3),
                WidgetHabitData(name: "Read",         iconName: "book.fill",            colorHex: "F59E0B", isCompleted: false, streak: 1),
                WidgetHabitData(name: "Journal",      iconName: "pencil",               colorHex: "8B5CF6", isCompleted: true,  streak: 5),
            ],
            graphIntensities: (0..<105).map { i in
                let w = Double(i / 7)
                return min(1, (w / 14.0) * Double.random(in: 0.6...1.4))
            }
        )
    }

    static func load() -> WidgetPayload {
        guard
            let defaults = UserDefaults(suiteName: suiteName),
            let data     = defaults.data(forKey: defaultsKey),
            let payload  = try? JSONDecoder().decode(WidgetPayload.self, from: data)
        else { return .sample }
        return payload
    }

    func save() {
        guard
            let defaults = UserDefaults(suiteName: WidgetPayload.suiteName),
            let data     = try? JSONEncoder().encode(self)
        else { return }
        defaults.set(data, forKey: WidgetPayload.defaultsKey)
    }
}
