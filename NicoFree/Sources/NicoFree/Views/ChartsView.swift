import SwiftUI
import SwiftData
import Charts

struct ChartsView: View {
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]
    @Query private var allSessions: [QuitSession]
    @EnvironmentObject private var storeService: StoreService

    private var session: QuitSession? { activeSessions.first }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.md) {
                        savingsChart
                        cravingFrequencyChart
                        if storeService.isPro {
                            triggerBreakdownChart
                        } else {
                            proGateCard
                        }
                        Spacer(minLength: DS.Space.xxl)
                    }
                    .padding(.horizontal, DS.Space.md)
                    .padding(.top, DS.Space.md)
                }
            }
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Money Saved
    @ViewBuilder
    private var savingsChart: some View {
        let data = moneySavedData
        DarkChartCard(title: "Money Saved", icon: "dollarsign.circle.fill", iconColor: DS.Colors.emerald) {
            if data.isEmpty {
                emptyState("Savings start the moment you quit.")
            } else {
                Chart(data) { pt in
                    LineMark(
                        x: .value("Day", pt.date),
                        y: .value("Saved", pt.value)
                    )
                    .foregroundStyle(DS.Colors.emerald)
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Day", pt.date),
                        y: .value("Saved", pt.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [DS.Colors.emerald.opacity(0.3), DS.Colors.emerald.opacity(0.0)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
                .chartXAxis { AxisMarks(values: .stride(by: .day, count: 7)) {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(DS.Colors.textMuted)
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day()).foregroundStyle(DS.Colors.textMuted)
                }}
                .chartYAxis { AxisMarks { v in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(DS.Colors.textMuted)
                    AxisValueLabel {
                        if let val = v.as(Double.self) {
                            Text(val, format: .currency(code: Locale.current.currency?.identifier ?? "USD").precision(.fractionLength(0)))
                                .font(DS.Fonts.micro)
                                .foregroundStyle(DS.Colors.textMuted)
                        }
                    }
                }}
                .frame(height: 180)
            }
        }
    }

    // MARK: - Craving Frequency
    @ViewBuilder
    private var cravingFrequencyChart: some View {
        let data = cravingData
        DarkChartCard(title: "Craving Frequency", icon: "flame.fill", iconColor: DS.Colors.gold) {
            if data.isEmpty {
                emptyState("Log cravings to see how they decrease.")
            } else {
                Chart(data) { pt in
                    BarMark(
                        x: .value("Day", pt.date, unit: .day),
                        y: .value("Cravings", pt.value)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [DS.Colors.gold, DS.Colors.goldMuted],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .cornerRadius(4)
                }
                .chartXAxis { AxisMarks(values: .stride(by: .day, count: 2)) {
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(DS.Colors.textMuted)
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day()).foregroundStyle(DS.Colors.textMuted)
                }}
                .chartYAxis { AxisMarks { v in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(DS.Colors.textMuted)
                    AxisValueLabel {
                        if let val = v.as(Int.self) {
                            Text("\(val)")
                                .font(DS.Fonts.micro)
                                .foregroundStyle(DS.Colors.textMuted)
                        }
                    }
                }}
                .frame(height: 160)
            }
        }
    }

    // MARK: - Trigger Breakdown (Pro)
    @ViewBuilder
    private var triggerBreakdownChart: some View {
        if let s = session {
            let counts = Dictionary(grouping: s.cravingEntries, by: { $0.trigger })
                .mapValues { $0.count }
                .sorted { $0.value > $1.value }

            DarkChartCard(title: "Craving Triggers", icon: "chart.bar.fill", iconColor: DS.Colors.emerald) {
                if counts.isEmpty {
                    emptyState("Log cravings to see trigger patterns.")
                } else {
                    Chart(counts, id: \.key) { item in
                        BarMark(
                            x: .value("Count", item.value),
                            y: .value("Trigger", item.key)
                        )
                        .foregroundStyle(DS.Colors.gold.gradient)
                        .cornerRadius(4)
                    }
                    .chartXAxis { AxisMarks {
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5)).foregroundStyle(DS.Colors.textMuted)
                        AxisValueLabel().foregroundStyle(DS.Colors.textMuted)
                    }}
                    .chartYAxis { AxisMarks {
                        AxisValueLabel().foregroundStyle(DS.Colors.textSecondary)
                    }}
                    .frame(height: max(CGFloat(counts.count) * 40, 100))
                }
            }
        }
    }

    // MARK: - Pro Gate
    @ViewBuilder
    private var proGateCard: some View {
        VStack(spacing: DS.Space.md) {
            Image(systemName: "lock.fill")
                .font(.system(size: 28))
                .foregroundStyle(DS.Colors.gold)
            Text("Craving Trigger Analysis")
                .font(DS.Fonts.headline)
                .foregroundStyle(DS.Colors.textPrimary)
            Text("See which situations trigger your cravings most.\nAvailable with NicoFree Pro.")
                .font(DS.Fonts.body)
                .foregroundStyle(DS.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(DS.Space.lg)
        .goldCard(glowing: true)
    }

    // MARK: - Data
    private var moneySavedData: [ChartPoint] {
        guard let s = session else { return [] }
        let pricePerCig = s.packPrice / Double(s.packSize)
        let costPerDay  = Double(s.cigarettesPerDay) * pricePerCig
        return (0...30).compactMap { day -> ChartPoint? in
            guard let date = Calendar.current.date(byAdding: .day, value: -30 + day, to: Date()),
                  date >= s.quitDate else { return nil }
            let elapsed = max(date.timeIntervalSince(s.quitDate) / 86400, 0)
            return ChartPoint(date: date, value: costPerDay * elapsed)
        }
    }

    private var cravingData: [ChartPoint] {
        guard let s = session else { return [] }
        let cal = Calendar.current
        return (0..<14).compactMap { daysBack -> ChartPoint? in
            guard let date = cal.date(byAdding: .day, value: -daysBack, to: Date()) else { return nil }
            let count = s.cravingEntries.filter { cal.isDate($0.timestamp, inSameDayAs: date) }.count
            return ChartPoint(date: date, value: Double(count))
        }.reversed()
    }

    @ViewBuilder
    private func emptyState(_ message: String) -> some View {
        Text(message)
            .font(DS.Fonts.body)
            .foregroundStyle(DS.Colors.textMuted)
            .multilineTextAlignment(.center)
            .frame(height: 120)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Chart Card
private struct DarkChartCard<Content: View>: View {
    let title: String
    let icon: String
    let iconColor: Color
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Label(title, systemImage: icon)
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textSecondary)
                .symbolRenderingMode(.palette)
                .foregroundStyle(iconColor, DS.Colors.textSecondary)
            content
        }
        .padding(DS.Space.md)
        .goldCard()
    }
}

private struct ChartPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}
