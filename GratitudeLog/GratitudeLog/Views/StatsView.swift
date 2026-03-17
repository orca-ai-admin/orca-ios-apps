import SwiftUI
import Charts

// MARK: - GardenView (StatsView file — named StatsView for xcodeproj compatibility)

struct StatsView: View {
    @Environment(JournalViewModel.self) private var vm
    @Environment(StoreViewModel.self)   private var storeVM
    @State private var appeared = false
    @State private var selectedEntry: GratitudeEntry?

    private var gardenWeeks: [[GardenDay]] { vm.gardenWeeks(weeksBack: 52) }
    private var reflection: JournalViewModel.MonthReflection { vm.monthlyReflection() }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.lg) {
                        gardenHeader
                        gardenGrid
                        gardenLegend
                        monthlyReflectionCard
                        moodChartCard
                        Color.clear.frame(height: DS.Space.xl)
                    }
                    .padding(.horizontal, DS.Space.lg)
                    .padding(.top, DS.Space.lg)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(DS.Colors.navBar, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "leaf.fill")
                            .foregroundStyle(DS.Colors.green)
                            .font(.system(size: 14))
                        Text("Your Garden")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textMain)
                    }
                }
            }
            .sheet(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry)
                    .environment(vm)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) { appeared = true }
        }
    }

    // MARK: - Header

    private var gardenHeader: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(vm.totalEntryCount == 0
                         ? "Plant your first seed"
                         : "\(vm.totalEntryCount) moments of gratitude")
                        .font(DS.Fonts.journalTitle)
                        .foregroundStyle(DS.Colors.textMain)
                    Text("Every entry makes your garden grow")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textFaint)
                }
                Spacer()
            }

            HStack(spacing: DS.Space.md) {
                gardenStat("flame.fill", value: "\(vm.currentStreak)", label: "Streak")
                gardenStat("trophy.fill", value: "\(vm.longestStreak)", label: "Best")
                gardenStat("calendar", value: weeksCoveredStr, label: "Weeks")
            }
        }
        .padding(DS.Space.md)
        .goldCard()
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 12)
    }

    private var weeksCoveredStr: String {
        let count = gardenWeeks.flatMap { $0 }.filter { $0.hasEntry }.count
        guard count > 0 else { return "0" }
        return "\(Int(ceil(Double(count) / 7.0)))"
    }

    @ViewBuilder
    private func gardenStat(_ symbol: String, value: String, label: String) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: symbol).font(.system(size: 13))
                Text(value)
                    .font(DS.Fonts.metricSm)
                    .foregroundStyle(DS.Colors.textMain)
            }
            Text(label)
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Garden Grid

    private var gardenGrid: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            HStack {
                Text("52-Week Garden")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSub)
                Spacer()
                Text(Date().formatted(.dateTime.month(.wide).year()))
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 3) {
                    // Day-of-week labels
                    dayLabels

                    // Weeks
                    LazyHStack(alignment: .top, spacing: 3) {
                        ForEach(Array(gardenWeeks.enumerated()), id: \.offset) { wi, week in
                            VStack(spacing: 3) {
                                ForEach(week) { day in
                                    gardenCell(day: day, weekIndex: wi)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
                .padding(.trailing, DS.Space.sm)
            }
        }
        .padding(DS.Space.md)
        .goldCard()
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 16)
        .animation(.easeOut(duration: 0.5).delay(0.15), value: appeared)
    }

    private var dayLabels: some View {
        VStack(alignment: .trailing, spacing: 3) {
            ForEach(["M", "T", "W", "T", "F", "S", "S"], id: \.self) { d in
                Text(d)
                    .font(DS.Fonts.micro)
                    .foregroundStyle(DS.Colors.textFaint)
                    .frame(width: 10, height: 11)
            }
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private func gardenCell(day: GardenDay, weekIndex: Int) -> some View {
        let cellSize: CGFloat = 11

        Group {
            if day.hasEntry, let entry = day.entry {
                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        RadialGradient(
                            colors: [day.color.opacity(0.95), day.color.opacity(0.65)],
                            center: .center, startRadius: 0, endRadius: cellSize
                        )
                    )
                    .shadow(color: day.color.opacity(0.55), radius: 4, x: 0, y: 0)
                    .onTapGesture { selectedEntry = entry }
            } else if day.isPast {
                RoundedRectangle(cornerRadius: 3)
                    .fill(DS.Colors.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(DS.Colors.divider, lineWidth: 0.5)
                    )
            } else {
                // Future day
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(DS.Colors.divider.opacity(0.3), lineWidth: 0.5)
                    )
            }
        }
        .frame(width: cellSize, height: cellSize)
        .scaleEffect(appeared ? 1 : 0.5)
        .animation(
            .spring(response: 0.4, dampingFraction: 0.7)
            .delay(0.2 + Double(weekIndex) * 0.008),
            value: appeared
        )
    }

    // MARK: - Legend

    private var gardenLegend: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Space.sm) {
                legendItem(color: DS.Colors.gold,      label: "General")
                legendItem(color: DS.Colors.rose,      label: "People")
                legendItem(color: DS.Colors.green,     label: "Health")
                legendItem(color: DS.Colors.limeGreen, label: "Nature")
                legendItem(color: DS.Colors.amber,     label: "Work")
            }
            .padding(.horizontal, DS.Space.sm)
        }
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.25), value: appeared)
    }

    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color.opacity(0.85))
                .frame(width: 10, height: 10)
                .shadow(color: color.opacity(0.5), radius: 2)
            Text(label)
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textSub)
        }
    }

    // MARK: - Monthly Reflection

    private var monthlyReflectionCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.md) {
            HStack {
                Text("This Month")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSub)
                Spacer()
                Text(reflection.month.formatted(.dateTime.month(.wide)))
                    .font(DS.Fonts.caption)
                    .foregroundStyle(DS.Colors.textFaint)
            }

            if reflection.totalEntries == 0 {
                Text("Start logging to see your monthly reflection")
                    .font(DS.Fonts.journalEntry)
                    .foregroundStyle(DS.Colors.textFaint)
                    .italic()
                    .padding(.vertical, DS.Space.sm)
            } else {
                // Entry count
                Text("You logged gratitude on \(reflection.totalEntries) day\(reflection.totalEntries == 1 ? "" : "s") this month")
                    .font(DS.Fonts.journalEntry)
                    .foregroundStyle(DS.Colors.textMain)
                    .lineSpacing(4)

                // Tag breakdown
                if !reflection.tagCounts.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Most grateful for:")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textFaint)

                        ForEach(reflection.tagCounts.prefix(4), id: \.tag.rawValue) { item in
                            tagBar(item)
                        }
                    }
                }

                // Top themes
                if !reflection.themes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Common themes:")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textFaint)

                        FlowRow(tags: reflection.themes.map { "· " + $0 }, color: DS.Colors.gold)
                    }
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.3), value: appeared)
    }

    private func tagBar(_ item: (tag: GratitudeTag, count: Int)) -> some View {
        let maxCount = reflection.tagCounts.first?.count ?? 1
        let ratio = CGFloat(item.count) / CGFloat(max(maxCount, 1))

        return HStack(spacing: DS.Space.sm) {
            Text(item.tag.label)
                .font(DS.Fonts.caption)
                .foregroundStyle(DS.Colors.textSub)
                .frame(width: 110, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(DS.Colors.cardBright)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(item.tag.gardenColor.opacity(0.8))
                        .frame(width: geo.size.width * ratio, height: 8)
                }
            }
            .frame(height: 8)

            Text("\(item.count)")
                .font(DS.Fonts.micro)
                .foregroundStyle(DS.Colors.textFaint)
                .frame(width: 20, alignment: .trailing)
        }
    }

    // MARK: - Mood Chart

    private var moodChartCard: some View {
        let moodData = vm.moodTrend(days: storeVM.isPremium ? 30 : 7)

        return VStack(alignment: .leading, spacing: DS.Space.sm) {
            HStack {
                Text(storeVM.isPremium ? "Mood Trend · 30 Days" : "Mood Trend · 7 Days")
                    .font(DS.Fonts.subhead)
                    .foregroundStyle(DS.Colors.textSub)
                Spacer()
                if !storeVM.isPremium {
                    Text("Pro: 30 days")
                        .font(DS.Fonts.micro)
                        .foregroundStyle(DS.Colors.amber)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(DS.Colors.amber.opacity(0.12))
                        .clipShape(Capsule())
                }
            }

            if moodData.isEmpty {
                Text("Log a few entries to see your mood trend")
                    .font(DS.Fonts.journalEntry)
                    .foregroundStyle(DS.Colors.textFaint)
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, DS.Space.lg)
            } else {
                Chart(moodData, id: \.date) { point in
                    LineMark(x: .value("Date", point.date), y: .value("Mood", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(DS.Colors.gold)
                    AreaMark(x: .value("Date", point.date), y: .value("Mood", point.value))
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(DS.Gradients.cardGlow)
                    PointMark(x: .value("Date", point.date), y: .value("Mood", point.value))
                        .foregroundStyle(DS.Colors.gold)
                        .symbolSize(30)
                }
                .chartYScale(domain: 1...5)
                .chartYAxis {
                    AxisMarks(values: [1, 3, 5]) { val in
                        AxisValueLabel {
                            if let v = val.as(Int.self) {
                                let label = Mood.allCases.first { Int($0.numericValue) == v }?.label ?? ""
                                Text(label).font(.system(size: 10))
                            }
                        }
                        AxisGridLine().foregroundStyle(DS.Colors.divider)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisGridLine().foregroundStyle(DS.Colors.divider)
                        AxisValueLabel()
                            .foregroundStyle(DS.Colors.textFaint)
                            .font(DS.Fonts.micro)
                    }
                }
                .frame(height: 160)
            }
        }
        .padding(DS.Space.md)
        .goldCard()
        .opacity(appeared ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.35), value: appeared)
    }
}

// MARK: - FlowRow (tag chips in a wrapping layout)

private struct FlowRow: View {
    let tags: [String]
    let color: Color

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 80), spacing: 6)],
            alignment: .leading,
            spacing: 6
        ) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(DS.Fonts.caption)
                    .foregroundStyle(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.12))
                    .clipShape(Capsule())
            }
        }
    }
}
