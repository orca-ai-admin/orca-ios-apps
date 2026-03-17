import WidgetKit
import SwiftUI

// MARK: - Widget entry
struct NicoFreeEntry: TimelineEntry {
    let date: Date
    let daysSmokeFree: Int
    let moneySaved: Double
    let nextMilestoneTitle: String
    let nextMilestoneIcon: String
}

// MARK: - Provider
struct NicoFreeProvider: TimelineProvider {
    private let sharedDefaults = UserDefaults(suiteName: "group.com.orcaai.nicofree")

    func placeholder(in context: Context) -> NicoFreeEntry {
        NicoFreeEntry(date: .now, daysSmokeFree: 14, moneySaved: 58.40, nextMilestoneTitle: "2 Weeks", nextMilestoneIcon: "🚶")
    }

    func getSnapshot(in context: Context, completion: @escaping (NicoFreeEntry) -> Void) {
        completion(makeEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NicoFreeEntry>) -> Void) {
        let entry = makeEntry()
        // Refresh every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func makeEntry() -> NicoFreeEntry {
        let days    = sharedDefaults?.integer(forKey: "daysSmokeFree") ?? 0
        let money   = sharedDefaults?.double(forKey: "moneySaved")     ?? 0
        let title   = sharedDefaults?.string(forKey: "nextMilestoneTitle") ?? "Keep going"
        let icon    = sharedDefaults?.string(forKey: "nextMilestoneIcon")  ?? "🏅"
        return NicoFreeEntry(
            date: .now,
            daysSmokeFree: days,
            moneySaved: money,
            nextMilestoneTitle: title,
            nextMilestoneIcon: icon
        )
    }
}

// MARK: - Small Widget
struct NicoFreeSmallView: View {
    let entry: NicoFreeEntry

    var body: some View {
        ZStack {
            Color(red: 0.102, green: 0.082, blue: 0.063) // DS.Colors.appBackground
            VStack(spacing: 4) {
                Text("DAY")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .kerning(3)
                Text("\(entry.daysSmokeFree)")
                    .font(.system(size: 52, weight: .thin, design: .rounded))
                    .foregroundStyle(Color(red: 0.961, green: 0.651, blue: 0.137)) // gold
                    .minimumScaleFactor(0.7)
                Text("SMOKE FREE")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .kerning(2)
            }
        }
        .containerBackground(
            Color(red: 0.102, green: 0.082, blue: 0.063),
            for: .widget
        )
    }
}

// MARK: - Medium Widget
struct NicoFreeMediumView: View {
    let entry: NicoFreeEntry

    var body: some View {
        HStack(spacing: 0) {
            // Streak
            VStack(spacing: 3) {
                Text("DAY")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
                    .kerning(3)
                Text("\(entry.daysSmokeFree)")
                    .font(.system(size: 48, weight: .thin, design: .rounded))
                    .foregroundStyle(Color(red: 0.961, green: 0.651, blue: 0.137))
                    .minimumScaleFactor(0.6)
                Text("SMOKE FREE")
                    .font(.system(size: 8, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
                    .kerning(2)
            }
            .frame(maxWidth: .infinity)

            Divider()
                .frame(width: 1)
                .background(Color(red: 0.961, green: 0.651, blue: 0.137).opacity(0.2))

            // Stats
            VStack(alignment: .leading, spacing: 10) {
                widgetStatRow(
                    icon: "dollarsign.circle.fill",
                    color: Color(red: 0.204, green: 0.784, blue: 0.416),
                    value: entry.moneySaved.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0)))
                )
                widgetStatRow(
                    icon: entry.nextMilestoneIcon.isEmpty ? "flag.fill" : "heart.fill",
                    color: Color(red: 0.961, green: 0.651, blue: 0.137),
                    value: entry.nextMilestoneTitle
                )
            }
            .padding(.leading, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .containerBackground(
            Color(red: 0.102, green: 0.082, blue: 0.063),
            for: .widget
        )
    }

    @ViewBuilder
    private func widgetStatRow(icon: String, color: Color, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

// MARK: - Widget definition
@main
struct NicoFreeWidget: Widget {
    let kind = "NicoFreeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NicoFreeProvider()) { entry in
            NicoFreeSmallView(entry: entry)
        }
        .configurationDisplayName("NicoFree")
        .description("Streak, savings, and next milestone.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
