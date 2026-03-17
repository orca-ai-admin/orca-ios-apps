import SwiftUI
import SwiftData

// MARK: - NRT Tracker (Nicotine Replacement Therapy)
struct NRTTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<QuitSession> { $0.isActive == true })
    private var activeSessions: [QuitSession]

    @State private var selectedType: NRTType = .patch
    @State private var dosageMg: Double = 14.0
    @State private var notes = ""
    @State private var saved = false

    private var session: QuitSession? { activeSessions.first }

    private var todayEntries: [NRTEntry] {
        let cal = Calendar.current
        return (session?.nrtEntries ?? [])
            .filter { cal.isDateInToday($0.timestamp) }
            .sorted { $0.timestamp > $1.timestamp }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.appBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: DS.Space.md) {
                        logCard
                        if !todayEntries.isEmpty {
                            todayCard
                        }
                        Spacer(minLength: DS.Space.xxl)
                    }
                    .padding(.horizontal, DS.Space.md)
                    .padding(.top, DS.Space.md)
                }
            }
            .navigationTitle("NRT Tracker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .alert("NRT Logged", isPresented: $saved) {
            Button("OK") {}
        } message: {
            Text("Entry recorded for today.")
        }
    }

    @ViewBuilder
    private var logCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.md) {
            Text("Log NRT Use")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textSecondary)

            // Type picker
            Picker("Type", selection: $selectedType) {
                ForEach(NRTType.allCases, id: \.self) { type in
                    Label(type.displayName, systemImage: type.icon)
                        .tag(type)
                }
            }
            .pickerStyle(.segmented)
            .tint(DS.Colors.gold)

            // Dosage
            VStack(alignment: .leading, spacing: DS.Space.xs) {
                HStack {
                    Text("Dosage")
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textSecondary)
                    Spacer()
                    Text(String(format: "%.0f mg", dosageMg))
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(DS.Colors.gold)
                }
                Slider(value: $dosageMg, in: 2...21, step: 1)
                    .tint(DS.Colors.gold)
            }

            // Notes
            TextField("Notes (optional)", text: $notes)
                .font(DS.Fonts.body)
                .foregroundStyle(DS.Colors.textPrimary)
                .padding(DS.Space.sm)
                .background(DS.Colors.cardElevated)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.chip))
                .tint(DS.Colors.gold)

            Button("Log NRT Entry", action: saveEntry)
                .buttonStyle(GoldPrimaryButtonStyle())
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    @ViewBuilder
    private var todayCard: some View {
        VStack(alignment: .leading, spacing: DS.Space.sm) {
            Text("Today's Entries")
                .font(DS.Fonts.subhead)
                .foregroundStyle(DS.Colors.textSecondary)
            ForEach(todayEntries) { entry in
                HStack {
                    Label(entry.nrtType.displayName, systemImage: entry.nrtType.icon)
                        .font(DS.Fonts.subhead)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Spacer()
                    Text(String(format: "%.0f mg", entry.dosageMg))
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.gold)
                    Text(entry.timestamp, style: .time)
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textMuted)
                }
            }
        }
        .padding(DS.Space.md)
        .goldCard()
    }

    private func saveEntry() {
        guard let session else { return }
        let entry = NRTEntry(
            timestamp: Date(),
            type: selectedType,
            dosageMg: dosageMg,
            notes: notes.isEmpty ? nil : notes
        )
        session.nrtEntries.append(entry)
        modelContext.insert(entry)
        notes = ""
        saved = true
    }
}
