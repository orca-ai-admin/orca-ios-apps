// PomodoroFlowWidget.swift — PomodoroFlow
import WidgetKit
import SwiftUI

// MARK: - Shared Data
struct WidgetData {
    let sessionCount: Int
    let focusMinutes: Int
    let lastTaskLabel: String

    static func load() -> WidgetData {
        let d = UserDefaults(suiteName: "group.com.pomodoroflow")
        return WidgetData(
            sessionCount:   d?.integer(forKey: "todaySessionCount") ?? 0,
            focusMinutes:   d?.integer(forKey: "todayFocusMinutes") ?? 0,
            lastTaskLabel:  d?.string(forKey: "lastTaskLabel") ?? "Start focusing"
        )
    }
}

// MARK: - Timeline Entry
struct PomodoroEntry: TimelineEntry {
    let date: Date
    let sessionCount: Int
    let focusMinutes: Int
    let lastTaskLabel: String
}

// MARK: - Provider
struct PomodoroProvider: TimelineProvider {
    func placeholder(in context: Context) -> PomodoroEntry {
        PomodoroEntry(date: Date(), sessionCount: 3, focusMinutes: 75, lastTaskLabel: "Deep Work")
    }

    func getSnapshot(in context: Context, completion: @escaping (PomodoroEntry) -> Void) {
        let d = WidgetData.load()
        completion(PomodoroEntry(date: Date(), sessionCount: d.sessionCount, focusMinutes: d.focusMinutes, lastTaskLabel: d.lastTaskLabel))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PomodoroEntry>) -> Void) {
        let d = WidgetData.load()
        let entry = PomodoroEntry(date: Date(), sessionCount: d.sessionCount, focusMinutes: d.focusMinutes, lastTaskLabel: d.lastTaskLabel)
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Color helpers (duplicated — widget has no access to main app code)
private let zenBackground  = Color(red: 0.102, green: 0.078, blue: 0.071)  // #1A1412
private let zenAmber       = Color(red: 0.910, green: 0.659, blue: 0.220)  // #E8A838
private let zenSage        = Color(red: 0.431, green: 0.906, blue: 0.718)  // #6EE7B7
private let zenCardBg      = Color(red: 0.165, green: 0.133, blue: 0.110)  // #2A221C
private let zenTextPrimary = Color(red: 0.996, green: 0.953, blue: 0.780)  // #FEF3C7
private let zenTextSec     = Color(red: 0.659, green: 0.596, blue: 0.502)  // #A89880

// MARK: - Small Widget
struct SmallWidgetView: View {
    let entry: PomodoroEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(zenAmber)
                    .frame(width: 8, height: 8)
                    .shadow(color: zenAmber.opacity(0.6), radius: 4)
                Spacer()
                Image(systemName: "flame")
                    .font(.system(size: 11, weight: .light))
                    .foregroundStyle(zenAmber.opacity(0.6))
            }

            Spacer()

            Text("\(entry.sessionCount)")
                .font(.system(size: 44, weight: .light, design: .default))
                .foregroundStyle(zenAmber)
                .monospacedDigit()
                .shadow(color: zenAmber.opacity(0.4), radius: 8)

            Text(entry.sessionCount == 1 ? "session today" : "sessions today")
                .font(.system(size: 11, weight: .light))
                .foregroundStyle(zenTextSec)
        }
        .padding(14)
        .containerBackground(zenCardBg, for: .widget)
    }
}

// MARK: - Medium Widget
struct MediumWidgetView: View {
    let entry: PomodoroEntry

    private func formatMinutes(_ m: Int) -> String {
        if m >= 60 { return "\(m / 60)h \(m % 60)m" }
        return "\(m)m"
    }

    var body: some View {
        HStack(spacing: 20) {
            // Left: focus time
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(zenAmber)
                        .frame(width: 6, height: 6)
                        .shadow(color: zenAmber.opacity(0.6), radius: 3)
                    Text("Today")
                        .font(.system(size: 11, weight: .light))
                        .foregroundStyle(zenTextSec)
                }

                Text("\(entry.sessionCount)")
                    .font(.system(size: 40, weight: .light))
                    .foregroundStyle(zenAmber)
                    .monospacedDigit()
                    .shadow(color: zenAmber.opacity(0.4), radius: 8)

                Text(entry.sessionCount == 1 ? "session" : "sessions")
                    .font(.system(size: 11, weight: .light))
                    .foregroundStyle(zenTextSec)

                if entry.focusMinutes > 0 {
                    Text(formatMinutes(entry.focusMinutes))
                        .font(.system(size: 13, weight: .light))
                        .foregroundStyle(zenSage)
                        .monospacedDigit()
                }
            }

            Rectangle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 1)

            // Right: task
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 5) {
                    Image(systemName: "text.cursor")
                        .font(.system(size: 10, weight: .light))
                        .foregroundStyle(zenTextSec)
                    Text("Last task")
                        .font(.system(size: 10, weight: .light))
                        .foregroundStyle(zenTextSec)
                }

                Text(entry.lastTaskLabel)
                    .font(.system(size: 13, weight: .light))
                    .foregroundStyle(zenTextPrimary)
                    .lineLimit(3)

                Spacer()
            }
        }
        .padding(14)
        .containerBackground(zenCardBg, for: .widget)
    }
}

// MARK: - Entry View
struct PomodoroFlowWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: PomodoroEntry

    var body: some View {
        switch family {
        case .systemSmall:  SmallWidgetView(entry: entry)
        case .systemMedium: MediumWidgetView(entry: entry)
        default:            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget Configuration
struct PomodoroFlowWidget: Widget {
    let kind = "PomodoroFlowWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PomodoroProvider()) { entry in
            PomodoroFlowWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("PomodoroFlow")
        .description("Today's focus sessions at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Bundle
@main
struct PomodoroFlowWidgetBundle: WidgetBundle {
    var body: some Widget {
        PomodoroFlowWidget()
    }
}
