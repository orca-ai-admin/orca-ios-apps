import SwiftUI
import SwiftData

// MARK: - Home View
// Hero: Contribution Graph + Today's habits.
// The contribution graph is the FIRST thing you see.

struct HomeView: View {
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject private var store: StoreKitService
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]
    @Query private var allChains: [HabitChain]

    @State private var showCreate      = false
    @State private var showPaywall     = false
    @State private var editingHabit: Habit? = nil

    // Today's date label
    private var todayLabel: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEE, MMM d"
        return fmt.string(from: Date())
    }

    // Today's scheduled habits
    private var todayHabits: [Habit] {
        allHabits.filter { $0.isScheduled(on: Date()) }
    }

    // Standalone habits (no chain)
    private var standaloneHabits: [Habit] {
        todayHabits.filter { $0.chain == nil }
    }

    // Completion stats for today
    private var completedToday: Int {
        todayHabits.filter { $0.isCompletedToday }.count
    }
    private var totalToday: Int { todayHabits.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.lg) {
                    // ── Contribution Graph Hero ──────────────────────
                    ContributionGraphView(habits: allHabits)
                        .padding(.horizontal, DS.Spacing.md)

                    // ── Today header ─────────────────────────────────
                    todayHeader
                        .padding(.horizontal, DS.Spacing.md)

                    // ── Chain summaries ───────────────────────────────
                    if !chainedHabitsToday.isEmpty {
                        ForEach(allChains.filter { chain in
                            chain.habits.contains { $0.isScheduled(on: Date()) }
                        }) { chain in
                            ChainSummaryRow(chain: chain)
                                .padding(.horizontal, DS.Spacing.md)
                        }
                    }

                    // ── Standalone habits ─────────────────────────────
                    if !standaloneHabits.isEmpty {
                        VStack(spacing: DS.Spacing.sm) {
                            ForEach(standaloneHabits) { habit in
                                HabitRowView(habit: habit) {
                                    toggleHabit(habit)
                                }
                                .contextMenu {
                                    Button("Edit") { editingHabit = habit }
                                    Button("Delete", role: .destructive) { deleteHabit(habit) }
                                }
                            }
                        }
                        .padding(.horizontal, DS.Spacing.md)
                    }

                    // ── Empty state ───────────────────────────────────
                    if todayHabits.isEmpty {
                        emptyState
                            .padding(.horizontal, DS.Spacing.md)
                    }

                    // Bottom padding
                    Color.clear.frame(height: DS.Spacing.xl)
                }
                .padding(.top, DS.Spacing.sm)
            }
            .background(DS.Colors.background)
            .navigationTitle("HabitStack")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if store.canAddHabit(currentCount: allHabits.count) {
                            showCreate = true
                        } else {
                            showPaywall = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(DS.Colors.accent)
                    }
                }
            }
            .sheet(isPresented: $showCreate) {
                HabitCreationView()
            }
            .sheet(item: $editingHabit) { habit in
                HabitCreationView(editing: habit)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    // MARK: - Today Header
    private var todayHeader: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(todayLabel)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DS.Colors.textSecondary)
                HStack(spacing: DS.Spacing.sm) {
                    Text("Today")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(DS.Colors.textPrimary)
                    if totalToday > 0 {
                        // Progress pill
                        Text("\(completedToday)/\(totalToday)")
                            .font(DS.Typography.streakSmall)
                            .foregroundStyle(completedToday == totalToday ? DS.Colors.success : DS.Colors.accent)
                            .padding(.horizontal, DS.Spacing.sm)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(completedToday == totalToday
                                          ? DS.Colors.success.opacity(0.15)
                                          : DS.Colors.accent.opacity(0.15))
                            )
                            .contentTransition(.numericText())
                    }
                }
            }
            Spacer()

            // All done badge
            if totalToday > 0 && completedToday == totalToday {
                VStack {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(DS.Colors.success)
                        .transition(.scale.combined(with: .opacity))
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: completedToday)
            }
        }
    }

    // MARK: - Chained habits today
    private var chainedHabitsToday: [Habit] {
        allHabits.filter { $0.chain != nil && $0.isScheduled(on: Date()) }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: DS.Spacing.lg) {
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(DS.Colors.accent)

            VStack(spacing: DS.Spacing.sm) {
                Text("No habits yet")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("Start building your systems.\nTap + to add your first habit.")
                    .font(.system(size: 15))
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showCreate = true
            } label: {
                Label("Add Habit", systemImage: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, DS.Spacing.xl)
                    .padding(.vertical, DS.Spacing.sm + 4)
                    .background(DS.Colors.accent)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(DS.Spacing.xl)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }

    // MARK: - Actions
    private func toggleHabit(_ habit: Habit) {
        let today = Date()
        if habit.isCompleted(on: today) {
            // Undo completion
            let key = HabitLog.key(for: today)
            habit.logs.removeAll { $0.dayKey == key }
        } else {
            let log = HabitLog(habit: habit, at: today)
            ctx.insert(log)
            habit.logs.append(log)
            if habit.currentStreak > 0 {
                Haptics.success()
            }
        }
        updateWidgetData(habits: allHabits)
        try? ctx.save()
    }

    private func deleteHabit(_ habit: Habit) {
        NotificationService.shared.cancelReminder(for: habit)
        ctx.delete(habit)
        try? ctx.save()
        updateWidgetData(habits: allHabits)
    }
}

// MARK: - Chain Summary Row (compact)
struct ChainSummaryRow: View {
    @Environment(\.modelContext) private var ctx
    @Bindable var chain: HabitChain
    @State private var isExpanded = false
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]

    private var scheduledHabits: [Habit] {
        chain.orderedHabits.filter { $0.isScheduled(on: Date()) }
    }
    private var completed: Int { chain.completionCount(for: Date()) }
    private var total: Int { scheduledHabits.count }
    private var fraction: Double { chain.completionFraction(for: Date()) }

    var body: some View {
        VStack(spacing: 0) {
            // Chain header
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: DS.Spacing.sm) {
                    // Icon
                    ZStack {
                        RoundedRectangle(cornerRadius: DS.Radius.sm)
                            .fill(chain.color.opacity(0.2))
                            .frame(width: 36, height: 36)
                        Image(systemName: chain.iconName)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(chain.color)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text(chain.name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(DS.Colors.textPrimary)

                        // Progress bar
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(DS.Colors.border).frame(height: 4)
                                Capsule()
                                    .fill(fraction == 1 ? DS.Colors.success : chain.color)
                                    .frame(width: geo.size.width * fraction, height: 4)
                                    .animation(.spring(response: 0.5), value: fraction)
                            }
                        }
                        .frame(height: 4)
                    }

                    Spacer()

                    Text("\(completed)/\(total)")
                        .font(DS.Typography.streakSmall)
                        .foregroundStyle(fraction == 1 ? DS.Colors.success : DS.Colors.textSecondary)
                        .contentTransition(.numericText())

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(DS.Colors.textMuted)
                }
                .padding(DS.Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded habit list
            if isExpanded {
                Divider()
                    .background(DS.Colors.border)

                VStack(spacing: DS.Spacing.sm) {
                    ForEach(scheduledHabits) { habit in
                        HabitRowView(habit: habit) {
                            toggleHabit(habit)
                        }
                    }
                }
                .padding(DS.Spacing.md)
            }
        }
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(DS.Colors.border, lineWidth: 1)
        )
    }

    private func toggleHabit(_ habit: Habit) {
        let today = Date()
        if habit.isCompleted(on: today) {
            let key = HabitLog.key(for: today)
            habit.logs.removeAll { $0.dayKey == key }
        } else {
            let log = HabitLog(habit: habit, at: today)
            ctx.insert(log)
            habit.logs.append(log)
            if habit.currentStreak > 0 { Haptics.success() }
            else { Haptics.impact(.medium) }
        }
        updateWidgetData(habits: allHabits)
        try? ctx.save()
    }
}
