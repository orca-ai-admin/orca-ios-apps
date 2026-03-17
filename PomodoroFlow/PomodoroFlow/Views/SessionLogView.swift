// SessionLogView.swift — PomodoroFlow
import SwiftUI
import SwiftData

struct SessionLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PomodoroSession.date, order: .reverse) private var allSessions: [PomodoroSession]
    @State private var storeKit = StoreKitManager.shared
    @State private var showingPaywall = false
    @State private var appeared = false

    private var todaySessions: [PomodoroSession] {
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        return allSessions.filter { $0.date >= start }
    }

    private var visibleSessions: [PomodoroSession] {
        storeKit.isPremium ? allSessions : todaySessions
    }

    private var grouped: [(String, [PomodoroSession])] {
        let cal = Calendar.current
        let df = DateFormatter()
        df.dateStyle = .medium; df.timeStyle = .none

        var order: [String] = []
        var map: [String: [PomodoroSession]] = [:]

        for s in visibleSessions {
            let key = groupKey(s.date, cal: cal, df: df)
            if map[key] == nil {
                order.append(key)
                map[key] = []
            }
            map[key]?.append(s)
        }
        return order.compactMap { key in
            guard let sessions = map[key] else { return nil }
            return (key, sessions)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                if visibleSessions.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(grouped, id: \.0) { (label, sessions) in
                            Section {
                                ForEach(Array(sessions.enumerated()), id: \.element.id) { idx, s in
                                    SessionRowView(session: s)
                                        .listRowBackground(DS.Colors.cardBg)
                                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                            Button(role: .destructive) {
                                                modelContext.delete(s)
                                                try? modelContext.save()
                                            } label: {
                                                Label("Delete", systemImage: "trash")
                                            }
                                        }
                                        .opacity(appeared ? 1 : 0)
                                        .offset(y: appeared ? 0 : 16)
                                        .animation(.easeOut(duration: 0.3).delay(Double(min(idx, 8)) * 0.04), value: appeared)
                                }
                            } header: {
                                Text(label)
                                    .font(DS.Typography.caption)
                                    .foregroundStyle(DS.Colors.textTertiary)
                            }
                        }

                        if !storeKit.isPremium && allSessions.count > todaySessions.count {
                            Section {
                                historyUpsell
                                    .listRowBackground(DS.Colors.cardBg)
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.insetGrouped)
                    .onAppear { withAnimation { appeared = true } }
                }
            }
            .navigationTitle("Log")
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingPaywall) { PaywallView() }
    }

    private var emptyState: some View {
        VStack(spacing: DS.Spacing.md) {
            Image(systemName: "list.bullet.clipboard")
                .font(.system(size: 40, weight: .ultraLight))
                .foregroundStyle(DS.Colors.textTertiary)
            Text("No sessions yet")
                .font(DS.Typography.title3)
                .foregroundStyle(DS.Colors.textSecondary)
            Text("Complete a focus session\nto see it logged here.")
                .font(DS.Typography.subheadline)
                .foregroundStyle(DS.Colors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var historyUpsell: some View {
        Button { showingPaywall = true } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "lock")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(DS.Colors.focus)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock full history")
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("See all past sessions with Pro")
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundStyle(DS.Colors.textTertiary)
            }
        }
        .buttonStyle(.plain)
    }

    private func groupKey(_ date: Date, cal: Calendar, df: DateFormatter) -> String {
        let day = cal.startOfDay(for: date)
        if cal.isDateInToday(day)     { return "Today" }
        if cal.isDateInYesterday(day) { return "Yesterday" }
        return df.string(from: day)
    }
}

// MARK: - Session Row

struct SessionRowView: View {
    let session: PomodoroSession

    private var timeString: String {
        let df = DateFormatter()
        df.timeStyle = .short; df.dateStyle = .none
        return df.string(from: session.date)
    }

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            // Status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
                .softGlow(statusColor, intensity: session.completed && !session.interrupted ? 0.5 : 0)

            VStack(alignment: .leading, spacing: 3) {
                Text(session.taskLabel.isEmpty ? "Focus Session" : session.taskLabel)
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textPrimary)
                    .lineLimit(1)
                HStack(spacing: DS.Spacing.xxs) {
                    Text(session.sessionType.zenLabel)
                    Text("·")
                    Text("\(session.durationMinutes)m")
                    if session.interrupted {
                        Text("· interrupted")
                            .foregroundStyle(DS.Colors.longBreak.opacity(0.7))
                    }
                }
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.textTertiary)
            }

            Spacer()

            Text(timeString)
                .font(DS.Typography.caption)
                .foregroundStyle(DS.Colors.textTertiary)
                .monospacedDigit()
        }
        .padding(.vertical, DS.Spacing.xxs)
    }

    private var statusColor: Color {
        if session.interrupted { return DS.Colors.longBreak.opacity(0.6) }
        if session.completed   { return DS.Colors.shortBreak }
        return DS.Colors.textTertiary
    }
}
