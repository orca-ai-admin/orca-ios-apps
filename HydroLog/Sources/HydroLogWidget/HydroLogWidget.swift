import WidgetKit
import SwiftUI

// MARK: - Timeline Entry
struct HydroEntry: TimelineEntry {
    let date: Date
    let todayOz: Double
    let goalOz: Double

    var progress: Double { guard goalOz > 0 else { return 0 }; return min(todayOz / goalOz, 1.0) }
    var percentage: Int  { Int(progress * 100) }
    var goalMet: Bool    { todayOz >= goalOz }
}

// MARK: - Provider
struct HydroProvider: TimelineProvider {
    private let defaults = UserDefaults(suiteName: "group.com.hydrolog.app")

    func placeholder(in context: Context) -> HydroEntry {
        HydroEntry(date: .now, todayOz: 48, goalOz: 64)
    }

    func getSnapshot(in context: Context, completion: @escaping (HydroEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HydroEntry>) -> Void) {
        let entry = currentEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func currentEntry() -> HydroEntry {
        HydroEntry(
            date: .now,
            todayOz: defaults?.double(forKey: "todayTotal") ?? 0,
            goalOz:  defaults?.double(forKey: "dailyGoal") ?? 64
        )
    }
}

// MARK: - Widget Colors (embedded — no cross-target DS dependency)
private extension Color {
    static let hydro_oceanBg     = Color(red: 0.043, green: 0.098, blue: 0.161)  // #0B1929
    static let hydro_crystal     = Color(red: 0.220, green: 0.745, blue: 0.973)  // #38BDF8
    static let hydro_cyan        = Color(red: 0.404, green: 0.910, blue: 0.976)  // #67E8F9
    static let hydro_teal        = Color(red: 0.082, green: 0.722, blue: 0.647)  // #14B8A6
    static let hydro_card        = Color(red: 0.082, green: 0.133, blue: 0.220)  // #152238
}

// MARK: - Wave Shape (self-contained for widget target)
struct WidgetWaveShape: Shape {
    var fillLevel: CGFloat
    var phase: Double

    var animatableData: AnimatablePair<CGFloat, Double> {
        get { AnimatablePair(fillLevel, phase) }
        set { fillLevel = newValue.first; phase = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let level = min(max(fillLevel, 0), 1)
        let waterY = rect.height * (1.0 - level)
        let amp: CGFloat = 4
        let nearEdge = min(level * 6, 1.0) * min((1.0 - level) * 6, 1.0)
        let actualAmp = amp * nearEdge

        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: waterY))

        var x: CGFloat = 0
        while x <= rect.width {
            let angle = Double(x / rect.width) * 2.0 * 2 * .pi + phase
            let y = waterY + CGFloat(sin(angle)) * actualAmp
            path.addLine(to: CGPoint(x: x, y: y))
            x += 2
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// MARK: - Widget View
struct HydroWidgetView: View {
    let entry: HydroEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            Color.hydro_oceanBg

            switch family {
            case .systemSmall:  smallView
            case .systemMedium: mediumView
            default:            smallView
            }
        }
    }

    private var smallView: some View {
        VStack(spacing: 6) {
            // Mini wave circle
            ZStack {
                Circle()
                    .fill(Color.hydro_card)
                    .frame(width: 80, height: 80)

                WidgetWaveShape(fillLevel: entry.progress, phase: 0.5)
                    .fill(
                        LinearGradient(
                            colors: [Color.hydro_cyan, Color.hydro_crystal],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .clipShape(Circle())
                    .frame(width: 80, height: 80)

                Circle()
                    .strokeBorder(Color.hydro_crystal.opacity(0.4), lineWidth: 1.5)
                    .frame(width: 80, height: 80)

                Text("\(entry.percentage)%")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }

            Text(String(format: "%.0f / %.0f oz", entry.todayOz, entry.goalOz))
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(Color.hydro_crystal.opacity(0.8))
        }
        .padding(10)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            smallView

            VStack(alignment: .leading, spacing: 6) {
                Text("HydroLog")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(entry.goalMet ? "Goal reached!" : "Stay hydrated")
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(entry.goalMet ? Color.hydro_teal : Color.hydro_crystal.opacity(0.8))

                let remaining = max(entry.goalOz - entry.todayOz, 0)
                if remaining > 0 {
                    Text(String(format: "%.0f oz to go", remaining))
                        .font(.system(size: 11, design: .rounded))
                        .foregroundStyle(.white.opacity(0.6))
                }

                // Mini progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.hydro_card)
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(entry.goalMet ? Color.hydro_teal : Color.hydro_crystal)
                            .frame(width: geo.size.width * entry.progress, height: 6)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(16)
    }
}

// MARK: - Widget Configuration
struct HydroLogWidget: Widget {
    let kind: String = "HydroLogWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HydroProvider()) { entry in
            HydroWidgetView(entry: entry)
                .containerBackground(Color.hydro_oceanBg, for: .widget)
        }
        .configurationDisplayName("HydroLog")
        .description("Track your daily hydration progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview
#Preview(as: .systemSmall) {
    HydroLogWidget()
} timeline: {
    HydroEntry(date: .now, todayOz: 40, goalOz: 64)
    HydroEntry(date: .now, todayOz: 64, goalOz: 64)
}

#Preview(as: .systemMedium) {
    HydroLogWidget()
} timeline: {
    HydroEntry(date: .now, todayOz: 40, goalOz: 64)
}
