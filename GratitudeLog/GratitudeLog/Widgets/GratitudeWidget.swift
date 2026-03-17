import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

struct GratitudeWidgetEntry: TimelineEntry {
    let date: Date
    let streak: Int
    let hasEntryToday: Bool
    let totalEntries: Int
}

// MARK: - Provider

struct GratitudeWidgetProvider: TimelineProvider {
    private let defaults = UserDefaults(suiteName: "group.com.appfactory.gratitudelog")

    func placeholder(in context: Context) -> GratitudeWidgetEntry {
        GratitudeWidgetEntry(date: Date(), streak: 7, hasEntryToday: false, totalEntries: 42)
    }

    func getSnapshot(in context: Context, completion: @escaping (GratitudeWidgetEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<GratitudeWidgetEntry>) -> Void) {
        let entry = currentEntry()
        let nextMidnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        )
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }

    private func currentEntry() -> GratitudeWidgetEntry {
        GratitudeWidgetEntry(
            date: Date(),
            streak: defaults?.integer(forKey: "currentStreak") ?? 0,
            hasEntryToday: defaults?.bool(forKey: "hasEntryToday") ?? false,
            totalEntries: defaults?.integer(forKey: "totalEntries") ?? 0
        )
    }
}

// MARK: - Small Widget

struct GratitudeWidgetSmallView: View {
    let entry: GratitudeWidgetEntry

    // Golden hour mini palette (widget can't use DS directly, define inline)
    private let bgColor    = Color(red: 0.102, green: 0.090, blue: 0.078)
    private let goldColor  = Color(red: 0.984, green: 0.749, blue: 0.141)
    private let creamColor = Color(red: 0.996, green: 0.953, blue: 0.780)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "sun.max.fill")
                    .foregroundStyle(goldColor)
                    .font(.system(size: 13))
                Spacer()
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12))
                    Text("\(entry.streak)")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(goldColor)
                }
            }

            Spacer()

            Text(entry.hasEntryToday
                 ? "Gratitude\nlogged ✓"
                 : "What are you\ngrateful for?")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(creamColor)
                .fixedSize(horizontal: false, vertical: true)

            if !entry.hasEntryToday {
                Text("Tap to write")
                    .font(.system(size: 11))
                    .foregroundStyle(creamColor.opacity(0.5))
            }
        }
        .padding(12)
        .containerBackground(for: .widget) { bgColor }
    }
}

// MARK: - Medium Widget

struct GratitudeWidgetMediumView: View {
    let entry: GratitudeWidgetEntry

    private let bgColor    = Color(red: 0.102, green: 0.090, blue: 0.078)
    private let cardColor  = Color(red: 0.161, green: 0.141, blue: 0.125)
    private let goldColor  = Color(red: 0.984, green: 0.749, blue: 0.141)
    private let greenColor = Color(red: 0.525, green: 0.937, blue: 0.675)
    private let creamColor = Color(red: 0.996, green: 0.953, blue: 0.780)

    var body: some View {
        HStack(spacing: 16) {
            // Left: prompt
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "sun.max.fill")
                        .foregroundStyle(goldColor)
                        .font(.system(size: 12))
                    Text("GratitudeLog")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(creamColor.opacity(0.6))
                }

                Text(entry.hasEntryToday
                     ? "Today's gratitude\nlogged!"
                     : "What are you\ngrateful for today?")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(creamColor)
                    .fixedSize(horizontal: false, vertical: true)

                if !entry.hasEntryToday {
                    Text("Tap to open and reflect")
                        .font(.system(size: 11))
                        .foregroundStyle(creamColor.opacity(0.5))
                }

                Spacer()

                if entry.totalEntries > 0 {
                    Text("\(entry.totalEntries) moments of gratitude")
                        .font(.system(size: 10))
                        .foregroundStyle(greenColor.opacity(0.8))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Right: streak
            VStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 22))
                Text("\(entry.streak)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(goldColor)
                Text("Day Streak")
                    .font(.system(size: 10))
                    .foregroundStyle(creamColor.opacity(0.5))
            }
            .frame(width: 88)
            .padding(10)
            .background(goldColor.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(goldColor.opacity(0.2), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(14)
        .containerBackground(for: .widget) { bgColor }
    }
}

// MARK: - Widget Definitions

struct GratitudeWidget: Widget {
    let kind = "GratitudeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GratitudeWidgetProvider()) { entry in
            GratitudeWidgetSmallView(entry: entry)
                .widgetURL(URL(string: "gratitudelog://today"))
        }
        .configurationDisplayName("GratitudeLog")
        .description("Your daily gratitude prompt and streak.")
        .supportedFamilies([.systemSmall])
    }
}

struct GratitudeWidgetMedium: Widget {
    let kind = "GratitudeWidgetMedium"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GratitudeWidgetProvider()) { entry in
            GratitudeWidgetMediumView(entry: entry)
                .widgetURL(URL(string: "gratitudelog://today"))
        }
        .configurationDisplayName("GratitudeLog")
        .description("Your daily gratitude prompt and streak.")
        .supportedFamilies([.systemMedium])
    }
}
