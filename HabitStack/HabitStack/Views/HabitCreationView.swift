import SwiftUI
import SwiftData

// MARK: - Habit Creation / Edit View

struct HabitCreationView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \HabitChain.sortOrder) private var chains: [HabitChain]
    @Query(sort: \Habit.sortOrder) private var allHabits: [Habit]

    // Editing existing habit (nil = create new)
    var editing: Habit? = nil

    @State private var name          = ""
    @State private var iconName      = "star.fill"
    @State private var colorHex      = "3B82F6"
    @State private var frequency     = HabitFrequency.daily
    @State private var customDays    = Set<Int>()  // 0=Sun…6=Sat
    @State private var enableReminder = false
    @State private var reminderTime  = Date()
    @State private var selectedChainID: UUID? = nil

    @State private var showSymbolPicker = false

    private let dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

    var body: some View {
        NavigationStack {
            Form {
                // ── Habit Name + Icon ────────────────────────────
                Section {
                    HStack(spacing: DS.Spacing.md) {
                        // Icon button
                        Button {
                            showSymbolPicker = true
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: DS.Radius.sm)
                                    .fill(Color(hex: colorHex).opacity(0.2))
                                    .frame(width: 52, height: 52)
                                Image(systemName: iconName)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(Color(hex: colorHex))
                            }
                        }
                        .buttonStyle(.plain)

                        TextField("Habit name", text: $name)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(DS.Colors.textPrimary)
                    }
                } header: {
                    Text("Name & Icon")
                }
                .listRowBackground(DS.Colors.surface)

                // ── Color ────────────────────────────────────────
                Section("Color") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: DS.Spacing.sm) {
                            ForEach(DS.Colors.habitPalette, id: \.self) { hex in
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: colorHex == hex ? 3 : 0)
                                    )
                                    .scaleEffect(colorHex == hex ? 1.12 : 1)
                                    .animation(.spring(response: 0.3), value: colorHex)
                                    .onTapGesture {
                                        Haptics.impact(.light)
                                        colorHex = hex
                                    }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listRowBackground(DS.Colors.surface)

                // ── Frequency ────────────────────────────────────
                Section("Frequency") {
                    Picker("Frequency", selection: $frequency) {
                        ForEach(HabitFrequency.allCases, id: \.self) { freq in
                            Text(freq.displayName).tag(freq)
                        }
                    }
                    .pickerStyle(.segmented)
                    .tint(DS.Colors.accent)

                    if frequency == .custom {
                        // Day selector
                        HStack(spacing: DS.Spacing.xs) {
                            ForEach(0..<7, id: \.self) { i in
                                Button {
                                    if customDays.contains(i) { customDays.remove(i) }
                                    else { customDays.insert(i) }
                                } label: {
                                    Text(dayNames[i].prefix(1))
                                        .font(.system(size: 13, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(customDays.contains(i)
                                                    ? DS.Colors.accent
                                                    : DS.Colors.surface)
                                        .foregroundStyle(customDays.contains(i)
                                                         ? .white
                                                         : DS.Colors.textSecondary)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6)
                                                .stroke(DS.Colors.border, lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .listRowBackground(DS.Colors.surface)

                // ── Reminder ─────────────────────────────────────
                Section("Reminder") {
                    Toggle("Daily Reminder", isOn: $enableReminder)
                        .tint(DS.Colors.accent)
                    if enableReminder {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                            .colorScheme(.dark)
                    }
                }
                .listRowBackground(DS.Colors.surface)

                // ── Stack Assignment ──────────────────────────────
                if !chains.isEmpty {
                    Section("Add to Stack (optional)") {
                        Picker("Stack", selection: $selectedChainID) {
                            Text("None").tag(nil as UUID?)
                            ForEach(chains) { chain in
                                Label(chain.name, systemImage: chain.iconName)
                                    .tag(chain.id as UUID?)
                            }
                        }
                        .foregroundStyle(DS.Colors.textPrimary)
                    }
                    .listRowBackground(DS.Colors.surface)
                }
            }
            .scrollContentBackground(.hidden)
            .background(DS.Colors.background)
            .navigationTitle(editing == nil ? "New Habit" : "Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editing == nil ? "Add" : "Save") { save() }
                        .foregroundStyle(name.trimmingCharacters(in: .whitespaces).isEmpty
                                         ? DS.Colors.textMuted : DS.Colors.accent)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { populateIfEditing() }
            .sheet(isPresented: $showSymbolPicker) {
                SFSymbolPickerView(selected: $iconName)
            }
        }
    }

    // MARK: - Populate for editing
    private func populateIfEditing() {
        guard let h = editing else { return }
        name          = h.name
        iconName      = h.iconName
        colorHex      = h.colorHex
        frequency     = h.frequency
        customDays    = Set(h.customDays)
        enableReminder = h.reminderTime != nil
        reminderTime  = h.reminderTime ?? Date()
        selectedChainID = h.chain?.id
    }

    // MARK: - Save
    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let habit: Habit
        if let existing = editing {
            habit = existing
            // Clear chain assignment if changed
            if existing.chain?.id != selectedChainID {
                existing.chain?.habits.removeAll { $0.id == existing.id }
                existing.chain = nil
            }
        } else {
            habit = Habit(
                name: trimmed,
                iconName: iconName,
                colorHex: colorHex,
                frequency: frequency,
                customDays: Array(customDays).sorted(),
                reminderTime: enableReminder ? reminderTime : nil,
                sortOrder: allHabits.count
            )
            ctx.insert(habit)
        }

        habit.name       = trimmed
        habit.iconName   = iconName
        habit.colorHex   = colorHex
        habit.frequency  = frequency
        habit.customDays = Array(customDays).sorted()
        habit.reminderTime = enableReminder ? reminderTime : nil

        // Assign to chain
        if let chainID = selectedChainID,
           let chain = chains.first(where: { $0.id == chainID }) {
            habit.chain      = chain
            habit.chainOrder = chain.habits.count
            if !chain.habits.contains(where: { $0.id == habit.id }) {
                chain.habits.append(habit)
            }
        }

        // Schedule notification
        if enableReminder {
            NotificationService.shared.scheduleReminder(for: habit)
        } else {
            NotificationService.shared.cancelReminder(for: habit)
        }

        try? ctx.save()
        updateWidgetData(habits: allHabits + (editing == nil ? [habit] : []))
        dismiss()
    }
}
