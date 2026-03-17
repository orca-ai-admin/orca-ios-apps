import SwiftUI
import SwiftData

// MARK: - Log a Craving
struct CravingLogView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]

    @State private var selectedTrigger = "Stress"
    @State private var intensity: Double = 3
    @State private var notes = ""
    @State private var saved = false

    private let triggers = ["Stress", "Boredom", "After Meal", "Social", "Coffee", "Alcohol", "Habit", "Other"]
    private var session: QuitSession? { activeSessions.first }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.lg) {
                        // Flame header
                        VStack(spacing: DS.Space.sm) {
                            ZStack {
                                Circle()
                                    .fill(DS.Colors.gold.opacity(0.12))
                                    .frame(width: 72, height: 72)
                                Image(systemName: "flame.fill")
                                    .font(.system(size: 32))
                                    .foregroundStyle(DS.Colors.gold)
                            }
                            Text("You're stronger than this craving.")
                                .font(DS.Fonts.subhead)
                                .foregroundStyle(DS.Colors.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, DS.Space.lg)

                        // Intensity
                        VStack(alignment: .leading, spacing: DS.Space.sm) {
                            HStack {
                                Text("Intensity")
                                    .font(DS.Fonts.subhead)
                                    .foregroundStyle(DS.Colors.textSecondary)
                                Spacer()
                                Text(intensityLabel)
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundStyle(intensityColor)
                            }
                            Slider(value: $intensity, in: 1...5, step: 1)
                                .tint(intensityColor)
                            HStack {
                                Text("Mild").font(DS.Fonts.micro).foregroundStyle(DS.Colors.textMuted)
                                Spacer()
                                Text("Intense").font(DS.Fonts.micro).foregroundStyle(DS.Colors.textMuted)
                            }
                        }
                        .padding(DS.Space.md)
                        .goldCard()

                        // Trigger selection
                        VStack(alignment: .leading, spacing: DS.Space.sm) {
                            Text("What triggered it?")
                                .font(DS.Fonts.subhead)
                                .foregroundStyle(DS.Colors.textSecondary)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DS.Space.sm) {
                                ForEach(triggers, id: \.self) { trigger in
                                    Button {
                                        selectedTrigger = trigger
                                    } label: {
                                        Text(trigger)
                                            .font(DS.Fonts.subhead)
                                            .foregroundStyle(selectedTrigger == trigger ? DS.Colors.appBackground : DS.Colors.textSecondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, DS.Space.sm)
                                            .background(selectedTrigger == trigger ? DS.Colors.gold : DS.Colors.cardElevated)
                                            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))
                                    }
                                }
                            }
                        }
                        .padding(DS.Space.md)
                        .goldCard()

                        // Notes
                        VStack(alignment: .leading, spacing: DS.Space.sm) {
                            Text("Notes (optional)")
                                .font(DS.Fonts.subhead)
                                .foregroundStyle(DS.Colors.textSecondary)
                            TextField("What's happening right now?", text: $notes, axis: .vertical)
                                .font(DS.Fonts.body)
                                .foregroundStyle(DS.Colors.textPrimary)
                                .lineLimit(3...6)
                                .padding(DS.Space.sm)
                                .background(DS.Colors.cardElevated)
                                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))
                                .tint(DS.Colors.gold)
                        }
                        .padding(DS.Space.md)
                        .goldCard()

                        // Log it
                        Button(action: saveCraving) {
                            Label("Log This Craving", systemImage: "checkmark")
                        }
                        .buttonStyle(GoldPrimaryButtonStyle())

                        // Encouragement
                        HStack(spacing: DS.Space.xs) {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                            Text("Cravings typically pass in 3–5 minutes. You've got this.")
                                .font(DS.Fonts.caption)
                        }
                        .foregroundStyle(DS.Colors.textMuted)
                        .multilineTextAlignment(.center)

                        Spacer(minLength: DS.Space.xxl)
                    }
                    .padding(.horizontal, DS.Space.md)
                }
            }
            .navigationTitle("Craving Log")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }
        }
        .preferredColorScheme(.dark)
        .alert("Craving Logged", isPresented: $saved) {
            Button("OK") { dismiss() }
        } message: {
            Text("You acknowledged it and moved on. That's strength.")
        }
    }

    private var intensityLabel: String {
        switch Int(intensity) {
        case 1: return "Barely There"
        case 2: return "Mild"
        case 3: return "Moderate"
        case 4: return "Strong"
        default: return "Intense"
        }
    }

    private var intensityColor: Color {
        switch Int(intensity) {
        case 1, 2: return DS.Colors.emerald
        case 3:    return DS.Colors.gold
        default:   return DS.Colors.danger
        }
    }

    private func saveCraving() {
        guard let session else { return }
        let entry = CravingEntry(
            timestamp: Date(),
            intensity: Int(intensity),
            trigger: selectedTrigger,
            notes: notes.isEmpty ? nil : notes
        )
        session.cravingEntries.append(entry)
        modelContext.insert(entry)
        saved = true
    }
}

// MARK: - Craving History View
struct CravingHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]

    private var session: QuitSession? { activeSessions.first }

    private var sortedCravings: [CravingEntry] {
        (session?.cravingEntries ?? []).sorted { $0.timestamp > $1.timestamp }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                if sortedCravings.isEmpty {
                    VStack(spacing: DS.Space.md) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(DS.Colors.gold)
                        Text("No cravings logged yet.")
                            .font(DS.Fonts.headline)
                            .foregroundStyle(DS.Colors.textSecondary)
                        Text("When you feel a craving, log it here.\nEvery craving you outlast is a win.")
                            .font(DS.Fonts.body)
                            .foregroundStyle(DS.Colors.textMuted)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(sortedCravings) { entry in
                            CravingRowView(entry: entry)
                                .listRowBackground(DS.Colors.cardBackground)
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Craving History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(DS.Colors.gold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct CravingRowView: View {
    let entry: CravingEntry

    var body: some View {
        HStack(alignment: .top, spacing: DS.Space.sm) {
            // Intensity indicator
            RoundedRectangle(cornerRadius: 2)
                .fill(intensityColor(entry.intensity))
                .frame(width: 3, height: 44)

            VStack(alignment: .leading, spacing: DS.Space.xs) {
                HStack {
                    Text(entry.trigger)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Spacer()
                    Text(entry.timestamp, style: .date)
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textMuted)
                }
                HStack(spacing: DS.Space.xs) {
                    Text("Intensity: \(entry.intensity)/5")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textMuted)
                    if let notes = entry.notes, !notes.isEmpty {
                        Text("·")
                            .foregroundStyle(DS.Colors.textMuted)
                        Text(notes)
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textMuted)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(.vertical, DS.Space.xs)
    }

    private func intensityColor(_ intensity: Int) -> Color {
        switch intensity {
        case 1, 2: return DS.Colors.emerald
        case 3:    return DS.Colors.gold
        default:   return DS.Colors.danger
        }
    }
}
