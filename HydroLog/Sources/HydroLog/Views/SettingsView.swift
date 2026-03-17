import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Binding var showingPaywall: Bool

    @State private var goalText: String = ""
    @State private var name: String = ""
    @State private var weightLbs: Double = 150
    @State private var reminderStartHour: Int = 8
    @State private var reminderEndHour: Int = 22
    @State private var reminderInterval: Int = 2
    @State private var notificationsEnabled: Bool = true

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        ZStack {
            DS.Colors.oceanBg.ignoresSafeArea()

            List {
                profileSection
                    .listRowBackground(DS.Colors.cardSurface)

                goalSection
                    .listRowBackground(DS.Colors.cardSurface)

                remindersSection
                    .listRowBackground(DS.Colors.cardSurface)

                proSection
                    .listRowBackground(DS.Colors.cardSurface)

                aboutSection
                    .listRowBackground(DS.Colors.cardSurface)
            }
            .scrollContentBackground(.hidden)
            .listStyle(.insetGrouped)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackground(DS.Colors.oceanBg, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .preferredColorScheme(.dark)
        .onAppear { loadProfile() }
        .onDisappear { saveProfile() }
    }

    // MARK: - Profile
    private var profileSection: some View {
        Section("Profile") {
            HStack {
                Text("Name")
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                TextField("Your name", text: $name)
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(DS.Colors.textSecondary)
                    .onSubmit { saveProfile() }
            }

            HStack {
                Text("Weight")
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                Text(String(format: "%.0f lbs", weightLbs))
                    .foregroundStyle(DS.Colors.crystalBlue)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }

            Slider(value: $weightLbs, in: 80...350, step: 5)
                .tint(DS.Colors.crystalBlue)
                .onChange(of: weightLbs) { _, newW in
                    if let oz = Double(goalText), abs(oz - Double(Int(goalText) ?? 0)) < 1 {
                        // Only auto-update if goal hasn't been manually changed
                    }
                }
        }
    }

    // MARK: - Goal
    private var goalSection: some View {
        Section {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Goal")
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Recommended: \(Int(UserProfile.recommendedGoalOz(weightLbs: weightLbs))) oz")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
                Spacer()
                TextField("oz", text: $goalText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 65)
                    .foregroundStyle(DS.Colors.crystalBlue)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .onSubmit { saveProfile() }
                Text("oz")
                    .foregroundStyle(DS.Colors.textSecondary)
            }

            // Quick presets
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DS.Space.xs) {
                    ForEach([48, 64, 80, 96], id: \.self) { oz in
                        Button {
                            goalText = "\(oz)"
                            saveProfile()
                        } label: {
                            Text("\(oz) oz")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(goalText == "\(oz)" ? .white : DS.Colors.crystalBlue)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(goalText == "\(oz)" ? DS.Colors.crystalBlue : DS.Colors.crystalBlue.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("Daily Goal")
        }
    }

    // MARK: - Reminders
    private var remindersSection: some View {
        Section("Reminders") {
            Toggle("Enable Reminders", isOn: $notificationsEnabled)
                .tint(DS.Colors.crystalBlue)
                .onChange(of: notificationsEnabled) { _, enabled in
                    if enabled {
                        Task {
                            let granted = await NotificationService.shared.requestAuthorization()
                            if granted { saveAndReschedule() }
                        }
                    } else {
                        NotificationService.shared.cancelAllReminders()
                    }
                }

            if notificationsEnabled {
                Picker("Start Time", selection: $reminderStartHour) {
                    ForEach(5..<23, id: \.self) { h in
                        Text(hourLabel(h)).tag(h)
                    }
                }
                .onChange(of: reminderStartHour) { _, _ in saveAndReschedule() }
                .foregroundStyle(DS.Colors.textPrimary)

                Picker("End Time", selection: $reminderEndHour) {
                    ForEach(6..<24, id: \.self) { h in
                        Text(hourLabel(h)).tag(h)
                    }
                }
                .onChange(of: reminderEndHour) { _, _ in saveAndReschedule() }
                .foregroundStyle(DS.Colors.textPrimary)

                Picker("Remind Every", selection: $reminderInterval) {
                    Text("1 hour").tag(1)
                    Text("2 hours").tag(2)
                    Text("3 hours").tag(3)
                    Text("4 hours").tag(4)
                }
                .onChange(of: reminderInterval) { _, _ in saveAndReschedule() }
                .foregroundStyle(DS.Colors.textPrimary)
            }
        }
    }

    // MARK: - Pro
    private var proSection: some View {
        Section("HydroLog Pro") {
            if profile?.isPro == true {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(DS.Colors.crystalBlue)
                    Text("Pro Active")
                        .foregroundStyle(DS.Colors.textPrimary)
                    Spacer()
                    Text("Thank you!")
                        .font(DS.Fonts.caption)
                        .foregroundStyle(DS.Colors.textSecondary)
                }
            } else {
                Button {
                    showingPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "drop.fill")
                            .foregroundStyle(DS.Colors.crystalBlue)
                        Text("Upgrade to Pro")
                            .foregroundStyle(DS.Colors.textPrimary)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 1) {
                            Text("From $1.99/mo")
                                .font(DS.Fonts.caption)
                                .foregroundStyle(DS.Colors.crystalBlue)
                            Text("7-day free trial")
                                .font(.system(size: 10, design: .rounded))
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                        Image(systemName: "chevron.right")
                            .font(DS.Fonts.caption)
                            .foregroundStyle(DS.Colors.textTertiary)
                    }
                }
            }
        }
    }

    // MARK: - About
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(DS.Colors.textSecondary)
            }

            Button {
                if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    SKStoreReviewController.requestReview(in: scene)
                }
            } label: {
                Label("Rate HydroLog", systemImage: "star.fill")
                    .foregroundStyle(DS.Colors.textPrimary)
            }

            if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/hydrolog/privacy") {
                Link(destination: url) {
                    HStack {
                        Label("Privacy Policy", systemImage: "lock.shield")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(DS.Fonts.caption)
                    }
                    .foregroundStyle(DS.Colors.textPrimary)
                }
            }

            if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/hydrolog/terms") {
                Link(destination: url) {
                    HStack {
                        Label("Terms of Use", systemImage: "doc.text")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(DS.Fonts.caption)
                    }
                    .foregroundStyle(DS.Colors.textPrimary)
                }
            }
        }
    }

    // MARK: - Helpers
    private func hourLabel(_ hour: Int) -> String {
        let ampm = hour >= 12 ? "PM" : "AM"
        let h = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour)
        return "\(h):00 \(ampm)"
    }

    private func loadProfile() {
        guard let p = profile else { return }
        name = p.name
        goalText = String(Int(p.dailyGoalOz))
        weightLbs = p.weightLbs
        reminderStartHour = p.reminderStartHour
        reminderEndHour = p.reminderEndHour
        reminderInterval = p.reminderIntervalHours
    }

    private func saveProfile() {
        guard let p = profile else { return }
        p.name = name.isEmpty ? "" : name
        if let oz = Double(goalText), oz > 0 { p.dailyGoalOz = oz }
        p.weightLbs = weightLbs
        p.reminderStartHour = reminderStartHour
        p.reminderEndHour = reminderEndHour
        p.reminderIntervalHours = reminderInterval
        try? modelContext.save()
    }

    private func saveAndReschedule() {
        saveProfile()
        Task {
            await NotificationService.shared.scheduleReminders(
                startHour: reminderStartHour,
                endHour: reminderEndHour,
                intervalHours: reminderInterval
            )
        }
    }
}
