import Foundation
import SwiftData
import SwiftUI
import Observation
import UserNotifications
import WidgetKit

@Observable
final class JournalViewModel {
    var modelContext: ModelContext

    // MARK: - Draft State (Today's entry form)
    var draftItem1: String = ""
    var draftItem2: String = ""
    var draftItem3: String = ""
    var draftMood: Mood = .good
    var draftTags: Set<String> = []
    var showingPaywall: Bool = false

    // MARK: - Notification Prefs
    var notificationEnabled: Bool = false
    var notificationHour: Int = 21      // 9 PM default
    var notificationMinute: Int = 0

    // MARK: - Free tier
    let freeEntryLimit = 7

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadNotificationPreferences()
    }

    // MARK: - Fetching

    private func fetchAllEntries(order: SortOrder = .reverse) -> [GratitudeEntry] {
        let descriptor = FetchDescriptor<GratitudeEntry>(
            sortBy: [SortDescriptor(\.date, order: order)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    var allEntries: [GratitudeEntry] {
        fetchAllEntries(order: .reverse)
    }

    var allEntriesAscending: [GratitudeEntry] {
        fetchAllEntries(order: .forward)
    }

    var todayEntry: GratitudeEntry? {
        let start = Calendar.current.startOfDay(for: Date())
        guard let end = Calendar.current.date(byAdding: .day, value: 1, to: start) else { return nil }
        let descriptor = FetchDescriptor<GratitudeEntry>(
            predicate: #Predicate { $0.date >= start && $0.date < end }
        )
        return (try? modelContext.fetch(descriptor))?.first
    }

    var hasEntryToday: Bool { todayEntry != nil }

    var totalEntryCount: Int {
        (try? modelContext.fetchCount(FetchDescriptor<GratitudeEntry>())) ?? 0
    }

    var isAtFreeLimit: Bool { totalEntryCount >= freeEntryLimit }

    // MARK: - Streak

    var currentStreak: Int {
        let cal = Calendar.current
        let entries = fetchAllEntries()
        guard !entries.isEmpty else { return 0 }

        var checkDate = cal.startOfDay(for: Date())

        // If nothing today, allow yesterday to continue streak
        let hasToday = entries.contains { cal.isDate($0.date, inSameDayAs: checkDate) }
        if !hasToday {
            guard let yday = cal.date(byAdding: .day, value: -1, to: checkDate) else { return 0 }
            checkDate = yday
            guard entries.contains(where: { cal.isDate($0.date, inSameDayAs: checkDate) }) else { return 0 }
        }

        var streak = 0
        while true {
            if entries.contains(where: { cal.isDate($0.date, inSameDayAs: checkDate) }) {
                streak += 1
                guard let prev = cal.date(byAdding: .day, value: -1, to: checkDate) else { break }
                checkDate = prev
            } else {
                break
            }
        }
        return streak
    }

    var longestStreak: Int {
        let cal = Calendar.current
        let unique = Set(fetchAllEntries().map { cal.startOfDay(for: $0.date) }).sorted()
        guard unique.count > 0 else { return 0 }
        var longest = 1, current = 1
        for i in 1 ..< unique.count {
            let diff = cal.dateComponents([.day], from: unique[i - 1], to: unique[i]).day ?? 0
            if diff == 1 { current += 1; longest = max(longest, current) }
            else { current = 1 }
        }
        return longest
    }

    // MARK: - Garden Data

    /// Returns (date → entry) map for the garden grid
    /// Covers `weeksBack` weeks (default 52 = ~1 year)
    func gardenWeeks(weeksBack: Int = 52) -> [[GardenDay]] {
        let cal = Calendar.current
        let entries = fetchAllEntries()
        // Map day → entry (most recent per day wins)
        let byDay: [Date: GratitudeEntry] = Dictionary(
            entries.map { (cal.startOfDay(for: $0.date), $0) },
            uniquingKeysWith: { a, _ in a }
        )

        // Find Monday of current week
        var today = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: today)   // 1=Sun … 7=Sat
        // Adjust to Monday as column-start
        let daysFromMon = (weekday + 5) % 7   // 0=Mon, 1=Tue … 6=Sun
        guard let weekStart = cal.date(byAdding: .day, value: -daysFromMon, to: today) else { return [] }

        var columns: [[GardenDay]] = []
        for weekOffset in stride(from: weeksBack - 1, through: 0, by: -1) {
            guard let colStart = cal.date(byAdding: .day, value: -weekOffset * 7, to: weekStart) else { continue }
            var column: [GardenDay] = []
            for dayOffset in 0 ..< 7 {
                guard let dayDate = cal.date(byAdding: .day, value: dayOffset, to: colStart) else { continue }
                let isFuture = dayDate > today
                let entry = byDay[dayDate]
                column.append(GardenDay(date: dayDate, entry: entry, isFuture: isFuture))
            }
            columns.append(column)
        }
        return columns
    }

    // MARK: - Monthly Reflection

    struct MonthReflection {
        let month: Date
        let totalEntries: Int
        let tagCounts: [(tag: GratitudeTag, count: Int)]
        let avgMood: Double
        let themes: [String]     // most common words (simple word frequency)
    }

    func monthlyReflection(for date: Date = Date()) -> MonthReflection {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: date)
        guard let start = cal.date(from: comps),
              let end = cal.date(byAdding: .month, value: 1, to: start) else {
            return MonthReflection(month: date, totalEntries: 0, tagCounts: [], avgMood: 3, themes: [])
        }

        let entries = fetchAllEntries().filter { $0.date >= start && $0.date < end }
        guard !entries.isEmpty else {
            return MonthReflection(month: start, totalEntries: 0, tagCounts: [], avgMood: 3, themes: [])
        }

        // Tag counts
        var tagMap: [GratitudeTag: Int] = [:]
        for e in entries {
            for rawTag in e.tags {
                if let t = GratitudeTag(rawValue: rawTag) {
                    tagMap[t, default: 0] += 1
                }
            }
        }
        let sortedTags = tagMap.sorted { $0.value > $1.value }.map { (tag: $0.key, count: $0.value) }

        // Avg mood
        let avgMood = entries.map { $0.mood.numericValue }.reduce(0, +) / Double(entries.count)

        // Simple theme extraction: top words across all entry text
        let allText = entries.flatMap { [$0.item1, $0.item2, $0.item3] }.joined(separator: " ")
        let themes = topWords(from: allText, count: 6)

        return MonthReflection(
            month: start,
            totalEntries: entries.count,
            tagCounts: sortedTags,
            avgMood: avgMood,
            themes: themes
        )
    }

    private func topWords(from text: String, count: Int) -> [String] {
        let stopWords: Set<String> = ["the","a","an","and","or","but","in","on","at","to","for",
                                      "of","with","my","i","am","is","are","was","be","that","it",
                                      "so","this","just","have","had","has","do","did","not","no",
                                      "me","we","he","she","they","you","your","our","their","its"]
        let words = text.lowercased()
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { $0.count > 3 && !stopWords.contains($0) }
        let freq = words.reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        return freq.sorted { $0.value > $1.value }.prefix(count).map { $0.key.capitalized }
    }

    // MARK: - Mood Trend

    func moodTrend(days: Int = 30) -> [(date: Date, value: Double)] {
        let cal = Calendar.current
        guard let cutoff = cal.date(byAdding: .day, value: -days, to: Date()) else { return [] }
        let entries = fetchAllEntries().filter { $0.date >= cutoff }
        let grouped = Dictionary(grouping: entries) { cal.startOfDay(for: $0.date) }
        return grouped.map { date, dayEntries in
            let avg = dayEntries.map { $0.mood.numericValue }.reduce(0, +) / Double(dayEntries.count)
            return (date: date, value: avg)
        }.sorted { $0.date < $1.date }
    }

    // MARK: - Heatmap (kept for compatibility)

    func heatmapData(days: Int = 365) -> [(date: Date, count: Int)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let entries = fetchAllEntries()
        let grouped = Dictionary(grouping: entries) { cal.startOfDay(for: $0.date) }
        return (0 ..< days).compactMap { offset -> (date: Date, count: Int)? in
            guard let date = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            return (date: date, count: grouped[date]?.count ?? 0)
        }.reversed()
    }

    // MARK: - Save / Delete

    func saveEntry(isPremium: Bool) {
        let trimmed1 = draftItem1.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmed2 = draftItem2.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmed3 = draftItem3.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed1.isEmpty || !trimmed2.isEmpty || !trimmed3.isEmpty else { return }

        if let existing = todayEntry {
            existing.item1 = trimmed1
            existing.item2 = trimmed2
            existing.item3 = trimmed3
            existing.mood  = draftMood
            existing.tags  = Array(draftTags)
            try? modelContext.save()
            postSave()
            return
        }

        if !isPremium && isAtFreeLimit {
            showingPaywall = true
            return
        }

        let entry = GratitudeEntry(
            item1: trimmed1,
            item2: trimmed2,
            item3: trimmed3,
            mood: draftMood,
            tags: Array(draftTags)
        )
        modelContext.insert(entry)
        try? modelContext.save()
        postSave()
    }

    func deleteEntry(_ entry: GratitudeEntry) {
        modelContext.delete(entry)
        try? modelContext.save()
        syncWidget()
    }

    private func postSave() {
        clearDraft()
        syncWidget()
    }

    private func clearDraft() {
        draftItem1 = ""
        draftItem2 = ""
        draftItem3 = ""
        draftMood  = .good
        draftTags  = []
    }

    func clearDraftPublic() { clearDraft() }

    func loadTodayDraft() {
        guard let entry = todayEntry else { return }
        draftItem1 = entry.item1
        draftItem2 = entry.item2
        draftItem3 = entry.item3
        draftMood  = entry.mood
        draftTags  = Set(entry.tags)
    }

    // MARK: - Widget Sync

    func syncWidget() {
        let defaults = UserDefaults(suiteName: "group.com.appfactory.gratitudelog")
        defaults?.set(currentStreak,  forKey: "currentStreak")
        defaults?.set(hasEntryToday,  forKey: "hasEntryToday")
        defaults?.set(totalEntryCount, forKey: "totalEntries")
        defaults?.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Notifications

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async {
                self.notificationEnabled = granted
                if granted { self.scheduleNotification() }
            }
        }
    }

    func scheduleNotification() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let content = UNMutableNotificationContent()
        content.title = "Time to count your blessings 🌻"
        content.body  = "What are you grateful for today?"
        content.sound = .default

        var comps = DateComponents()
        comps.hour   = notificationHour
        comps.minute = notificationMinute
        let trigger  = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        center.add(UNNotificationRequest(identifier: "daily-gratitude", content: content, trigger: trigger))

        UserDefaults.standard.set(notificationHour,   forKey: "notificationHour")
        UserDefaults.standard.set(notificationMinute, forKey: "notificationMinute")
        UserDefaults.standard.set(true,               forKey: "notificationEnabled")
        notificationEnabled = true
    }

    func disableNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UserDefaults.standard.set(false, forKey: "notificationEnabled")
        notificationEnabled = false
    }

    private func loadNotificationPreferences() {
        notificationHour   = UserDefaults.standard.integer(forKey: "notificationHour")
        notificationMinute = UserDefaults.standard.integer(forKey: "notificationMinute")
        notificationEnabled = UserDefaults.standard.bool(forKey: "notificationEnabled")
        if notificationHour == 0 && notificationMinute == 0 { notificationHour = 21 }
    }
}

// MARK: - Garden Day Model

struct GardenDay: Identifiable {
    let id = UUID()
    let date: Date
    let entry: GratitudeEntry?
    let isFuture: Bool

    var hasEntry: Bool { entry != nil }
    var isPast: Bool { !isFuture }
    var color: Color {
        entry?.gardenColor ?? (isFuture ? .clear : DS.Colors.card)
    }
}
