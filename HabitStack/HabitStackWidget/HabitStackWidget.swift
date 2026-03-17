import WidgetKit
import SwiftUI

// MARK: - Widget Entry
struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let payload: WidgetPayload
}

// MARK: - Timeline Provider
struct HabitWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(date: Date(), payload: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitWidgetEntry) -> Void) {
        completion(HabitWidgetEntry(date: Date(), payload: .load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitWidgetEntry>) -> Void) {
        let entry   = HabitWidgetEntry(date: Date(), payload: .load())
        let midnight = Calendar.current.startOfDay(
            for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        )
        let timeline = Timeline(entries: [entry], policy: .after(midnight))
        completion(timeline)
    }
}

// MARK: - Widget View
struct HabitWidgetView: View {
    let entry: HabitWidgetEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemSmall:
            SmallWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

// MARK: - Medium Widget
struct MediumWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        HStack(spacing: 12) {
            // Left: habit list
            VStack(alignment: .leading, spacing: 6) {
                Text("Today")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color(hex: "94A3B8"))

                ForEach(Array(entry.payload.habits.prefix(4).enumerated()), id: \.offset) { _, habit in
                    HStack(spacing: 6) {
                        Image(systemName: habit.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 14))
                            .foregroundStyle(habit.isCompleted
                                             ? Color(hex: "10B981")
                                             : Color(hex: "475569"))

                        Text(habit.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color(hex: habit.isCompleted ? "94A3B8" : "E2E8F0"))
                            .lineLimit(1)

                        Spacer()

                        if habit.streak > 0 {
                            HStack(spacing: 2) {
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 9))
                                    .foregroundStyle(Color(hex: "F59E0B"))
                                Text("\(habit.streak)")
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(Color(hex: "F59E0B"))
                            }
                        }
                    }
                }
                Spacer()
            }

            Divider()
                .background(Color(hex: "334155"))

            // Right: mini contribution graph
            VStack(alignment: .leading, spacing: 4) {
                Text("Activity")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color(hex: "94A3B8"))

                WidgetMiniGraph(intensities: entry.payload.graphIntensities)
            }
        }
        .padding(14)
        .background(Color(hex: "0F172A"))
    }
}

// MARK: - Small Widget
struct SmallWidgetView: View {
    let entry: HabitWidgetEntry

    private var completedCount: Int {
        entry.payload.habits.filter { $0.isCompleted }.count
    }
    private var total: Int { entry.payload.habits.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color(hex: "3B82F6"))
                Text("Today")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(hex: "F1F5F9"))
            }

            Text("\(completedCount)/\(total)")
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundStyle(completedCount == total
                                 ? Color(hex: "10B981")
                                 : Color(hex: "F1F5F9"))

            Text("habits done")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "94A3B8"))

            Spacer()

            // Progress bar
            GeometryReader { geo in
                let fraction = total > 0 ? CGFloat(completedCount) / CGFloat(total) : 0
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(hex: "334155"))
                        .frame(height: 5)
                    Capsule()
                        .fill(completedCount == total ? Color(hex: "10B981") : Color(hex: "3B82F6"))
                        .frame(width: geo.size.width * fraction, height: 5)
                }
            }
            .frame(height: 5)
        }
        .padding(14)
        .background(Color(hex: "0F172A"))
    }
}

// MARK: - Widget Mini Graph (no SwiftData access)
struct WidgetMiniGraph: View {
    let intensities: [Double]

    private let weeks = 8 // show last 8 weeks for compact size
    private let days  = 7
    private let cell: CGFloat = 7
    private let gap:  CGFloat = 2

    private func color(for intensity: Double) -> Color {
        switch intensity {
        case 0:            return Color(hex: "1E293B")
        case 0.001...0.25: return Color(hex: "14532D")
        case 0.251...0.50: return Color(hex: "166534")
        case 0.501...0.75: return Color(hex: "15803D")
        default:           return Color(hex: "10B981")
        }
    }

    var body: some View {
        // Use the LAST 8 weeks of intensities
        let total = intensities.count
        let startIdx = max(0, total - weeks * days)
        let slice = Array(intensities[startIdx...])

        HStack(spacing: gap) {
            ForEach(0..<min(weeks, slice.count / days + 1), id: \.self) { w in
                VStack(spacing: gap) {
                    ForEach(0..<days, id: \.self) { d in
                        let idx = w * days + d
                        let intensity = idx < slice.count ? slice[idx] : 0
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(color(for: intensity))
                            .frame(width: cell, height: cell)
                    }
                }
            }
        }
    }
}

// MARK: - Widget Definition
struct HabitStackWidget: Widget {
    let kind = "HabitStackWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HabitWidgetProvider()) { entry in
            HabitWidgetView(entry: entry)
                .containerBackground(Color(hex: "0F172A"), for: .widget)
        }
        .configurationDisplayName("HabitStack")
        .description("Today's habits and activity graph.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}


