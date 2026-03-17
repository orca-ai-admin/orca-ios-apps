import Foundation
import SwiftData
import SwiftUI

@Model
final class GratitudeEntry {
    var id: UUID
    var date: Date
    var item1: String
    var item2: String
    var item3: String
    var moodRaw: String
    var tags: [String]
    var photoData: Data?   // Premium: stored photo attachment

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        item1: String = "",
        item2: String = "",
        item3: String = "",
        mood: Mood = .good,
        tags: [String] = [],
        photoData: Data? = nil
    ) {
        self.id = id
        self.date = date
        self.item1 = item1
        self.item2 = item2
        self.item3 = item3
        self.moodRaw = mood.rawValue
        self.tags = tags
        self.photoData = photoData
    }

    var mood: Mood {
        get { Mood(rawValue: moodRaw) ?? .good }
        set { moodRaw = newValue.rawValue }
    }

    var items: [String] {
        [item1, item2, item3].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var dayStart: Date {
        Calendar.current.startOfDay(for: date)
    }

    /// The primary tag used for garden coloring
    var primaryTag: GratitudeTag? {
        tags.compactMap { GratitudeTag(rawValue: $0) }.first
    }

    /// Color for the garden tile — gold if no specific tag
    var gardenColor: Color {
        primaryTag?.gardenColor ?? DS.Colors.gold
    }
}
