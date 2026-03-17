import SwiftUI
import SwiftData

// MARK: - Chains View
// Habit stacking: groups of habits in ordered chains.
// "Morning Stack": wake → bed → meditate → journal

struct ChainsView: View {
    @Environment(\.modelContext) private var ctx
    @EnvironmentObject private var store: StoreKitService
    @Query(sort: \HabitChain.sortOrder) private var chains: [HabitChain]
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]

    @State private var showCreateChain = false
    @State private var showPaywall     = false
    @State private var selectedChain: HabitChain? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.md) {
                    if chains.isEmpty {
                        emptyState
                            .padding(.horizontal, DS.Spacing.md)
                            .padding(.top, DS.Spacing.xl)
                    } else {
                        ForEach(chains) { chain in
                            ChainCardView(chain: chain) {
                                ctx.delete(chain)
                                try? ctx.save()
                            }
                            .padding(.horizontal, DS.Spacing.md)
                            .onTapGesture {
                                selectedChain = chain
                            }
                        }
                    }

                    Color.clear.frame(height: DS.Spacing.xl)
                }
                .padding(.top, DS.Spacing.sm)
            }
            .background(DS.Colors.background)
            .navigationTitle("Stacks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        if store.canAddChain(currentCount: chains.count) {
                            showCreateChain = true
                        } else {
                            showPaywall = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(DS.Colors.accent)
                    }
                }
            }
            .sheet(isPresented: $showCreateChain) {
                CreateChainView()
            }
            .sheet(item: $selectedChain) { chain in
                ChainDetailView(chain: chain)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: DS.Spacing.lg) {
            Image(systemName: "link.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(DS.Colors.accent)

            VStack(spacing: DS.Spacing.sm) {
                Text("Build a habit stack")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(DS.Colors.textPrimary)
                Text("Chain habits together.\nMorning → workout → journal.\nOne stack, one flow.")
                    .font(.system(size: 15))
                    .foregroundStyle(DS.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Button {
                showCreateChain = true
            } label: {
                Label("Create Stack", systemImage: "plus")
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
}

// MARK: - Chain Card
struct ChainCardView: View {
    @Bindable var chain: HabitChain
    var onDelete: () -> Void

    private var habits: [Habit] { chain.orderedHabits }
    private var completed: Int  { chain.completionCount(for: Date()) }
    private var total: Int      { habits.count }
    private var fraction: Double { chain.completionFraction(for: Date()) }

    var body: some View {
        VStack(spacing: DS.Spacing.md) {
            // Header
            HStack(spacing: DS.Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: DS.Radius.sm)
                        .fill(chain.color.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: chain.iconName)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(chain.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(chain.name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("\(total) habits")
                        .font(.system(size: 13))
                        .foregroundStyle(DS.Colors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(completed)/\(total)")
                        .font(DS.Typography.streakMedium)
                        .foregroundStyle(fraction == 1 ? DS.Colors.success : DS.Colors.textPrimary)
                        .contentTransition(.numericText())
                    Text("today")
                        .font(.system(size: 12))
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(DS.Colors.border)
                        .frame(height: 6)
                    Capsule()
                        .fill(fraction == 1
                              ? LinearGradient(colors: [DS.Colors.success, DS.Colors.success.opacity(0.7)],
                                               startPoint: .leading, endPoint: .trailing)
                              : LinearGradient(colors: [chain.color, chain.color.opacity(0.7)],
                                               startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * fraction, height: 6)
                        .animation(.spring(response: 0.5), value: fraction)
                }
            }
            .frame(height: 6)

            // Habit chain visual
            habitChainVisual
        }
        .padding(DS.Spacing.md)
        .background(DS.Colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg)
                .stroke(fraction == 1 ? DS.Colors.success.opacity(0.4) : DS.Colors.border, lineWidth: 1)
        )
        .contextMenu {
            Button("Delete Stack", role: .destructive, action: onDelete)
        }
    }

    // Horizontal chain of habit icons with arrows
    private var habitChainVisual: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Spacing.xs) {
                ForEach(Array(habits.prefix(6).enumerated()), id: \.element.id) { i, habit in
                    HStack(spacing: DS.Spacing.xs) {
                        // Habit bubble
                        VStack(spacing: 4) {
                            ZStack {
                                Circle()
                                    .fill(habit.isCompletedToday
                                          ? DS.Colors.success.opacity(0.2)
                                          : DS.Colors.surface)
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(habit.isCompletedToday
                                                    ? DS.Colors.success
                                                    : DS.Colors.border, lineWidth: 1.5)
                                    )
                                Image(systemName: habit.iconName)
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(habit.isCompletedToday
                                                     ? DS.Colors.success
                                                     : DS.Colors.textSecondary)
                            }
                            Text(habit.name.prefix(8) + (habit.name.count > 8 ? "…" : ""))
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(DS.Colors.textMuted)
                                .lineLimit(1)
                        }

                        // Arrow (not after last)
                        if i < habits.prefix(6).count - 1 {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(DS.Colors.textMuted)
                                .padding(.bottom, 16)
                        }
                    }
                }

                if habits.count > 6 {
                    Text("+\(habits.count - 6)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(DS.Colors.textMuted)
                        .padding(.bottom, 16)
                }
            }
        }
    }
}

// MARK: - Chain Detail
struct ChainDetailView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Bindable var chain: HabitChain
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]

    private var orderedHabits: [Habit] { chain.orderedHabits }
    private var completedCount: Int { chain.completionCount(for: Date()) }
    private var fraction: Double { chain.completionFraction(for: Date()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.lg) {
                    // Chain progress
                    VStack(spacing: DS.Spacing.sm) {
                        HStack {
                            Text("\(completedCount) of \(orderedHabits.count) complete")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(DS.Colors.textSecondary)
                            Spacer()
                            Text("\(Int(fraction * 100))%")
                                .font(DS.Typography.streakMedium)
                                .foregroundStyle(fraction == 1 ? DS.Colors.success : DS.Colors.accent)
                                .contentTransition(.numericText())
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(DS.Colors.border).frame(height: 8)
                                Capsule()
                                    .fill(fraction == 1 ? DS.Colors.success : DS.Colors.accent)
                                    .frame(width: geo.size.width * fraction, height: 8)
                                    .animation(.spring(response: 0.5), value: fraction)
                            }
                        }
                        .frame(height: 8)
                    }
                    .card()
                    .padding(.horizontal, DS.Spacing.md)

                    // Habits in chain
                    VStack(spacing: DS.Spacing.sm) {
                        ForEach(Array(orderedHabits.enumerated()), id: \.element.id) { i, habit in
                            VStack(spacing: 0) {
                                HabitRowView(habit: habit) {
                                    toggleHabit(habit)
                                }

                                if i < orderedHabits.count - 1 {
                                    HStack {
                                        Spacer()
                                        Image(systemName: "arrow.down")
                                            .font(.system(size: 12))
                                            .foregroundStyle(DS.Colors.textMuted)
                                        Spacer()
                                    }
                                    .frame(height: 20)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, DS.Spacing.md)

                    Color.clear.frame(height: DS.Spacing.xl)
                }
                .padding(.top, DS.Spacing.sm)
            }
            .background(DS.Colors.background)
            .navigationTitle(chain.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(DS.Colors.accent)
                }
            }
        }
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
            Haptics.impact(.medium)
            if habit.currentStreak > 0 { Haptics.success() }
        }
        updateWidgetData(habits: allHabits)
        try? ctx.save()
    }
}

// MARK: - Create Chain View
struct CreateChainView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]

    @State private var name       = ""
    @State private var iconName   = "link"
    @State private var colorHex   = "3B82F6"
    @State private var selected: Set<UUID> = []
    @State private var showSymbolPicker = false

    private var standaloneHabits: [Habit] {
        allHabits.filter { $0.chain == nil }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Stack Name") {
                    HStack {
                        Button {
                            showSymbolPicker = true
                        } label: {
                            Image(systemName: iconName)
                                .font(.system(size: 20))
                                .foregroundStyle(Color(hex: colorHex))
                                .frame(width: 40, height: 40)
                                .background(Color(hex: colorHex).opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)

                        TextField("Morning Routine", text: $name)
                            .font(.system(size: 16))
                    }
                }
                .listRowBackground(DS.Colors.surface)

                Section("Color") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DS.Spacing.sm) {
                            ForEach(DS.Colors.habitPalette, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle().stroke(Color.white, lineWidth: colorHex == hex ? 2 : 0)
                                    )
                                    .scaleEffect(colorHex == hex ? 1.1 : 1)
                                    .onTapGesture {
                                        withAnimation { colorHex = hex }
                                    }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listRowBackground(DS.Colors.surface)

                Section("Add Habits to Stack") {
                    if standaloneHabits.isEmpty {
                        Text("Create some standalone habits first")
                            .foregroundStyle(DS.Colors.textMuted)
                            .font(.system(size: 14))
                    } else {
                        ForEach(standaloneHabits) { habit in
                            HStack {
                                Image(systemName: habit.iconName)
                                    .foregroundStyle(habit.color)
                                    .frame(width: 24)
                                Text(habit.name)
                                    .foregroundStyle(DS.Colors.textPrimary)
                                Spacer()
                                if selected.contains(habit.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(DS.Colors.accent)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selected.contains(habit.id) {
                                    selected.remove(habit.id)
                                } else {
                                    selected.insert(habit.id)
                                }
                            }
                        }
                    }
                }
                .listRowBackground(DS.Colors.surface)
            }
            .scrollContentBackground(.hidden)
            .background(DS.Colors.background)
            .navigationTitle("New Stack")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") { save() }
                        .foregroundStyle(name.isEmpty ? DS.Colors.textMuted : DS.Colors.accent)
                        .disabled(name.isEmpty)
                }
            }
            .sheet(isPresented: $showSymbolPicker) {
                SFSymbolPickerView(selected: $iconName)
            }
        }
    }

    private func save() {
        let chain = HabitChain(name: name, iconName: iconName, colorHex: colorHex)
        ctx.insert(chain)

        let selectedHabits = allHabits
            .filter { selected.contains($0.id) }
            .sorted { $0.sortOrder < $1.sortOrder }

        for (i, habit) in selectedHabits.enumerated() {
            habit.chain       = chain
            habit.chainOrder  = i
        }

        try? ctx.save()
        dismiss()
    }
}
