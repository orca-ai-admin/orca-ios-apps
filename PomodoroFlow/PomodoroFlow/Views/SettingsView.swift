// SettingsView.swift — PomodoroFlow
import SwiftUI
import StoreKit

struct SettingsView: View {
    @State private var settings  = AppSettings.shared
    @State private var storeKit  = StoreKitManager.shared
    @State private var showingPaywall   = false
    @State private var showRestoreAlert = false
    @State private var restoreMessage   = ""

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Colors.background.ignoresSafeArea()

                List {
                    // MARK: Presets
                    Section {
                        ForEach(TimerPreset.allCases.filter { $0 != .custom }) { preset in
                            presetRow(preset)
                        }
                        if storeKit.isPremium {
                            customPresetRow
                        }
                    } header: {
                        sectionHeader("Timer Preset")
                    }

                    // MARK: Custom Durations (Pro)
                    if settings.selectedPreset == .custom && storeKit.isPremium {
                        Section {
                            Stepper("Focus: \(settings.workDuration) min",
                                    value: $settings.workDuration, in: 1...90)
                                .foregroundStyle(DS.Colors.textPrimary)
                            Stepper("Short break: \(settings.shortBreakDuration) min",
                                    value: $settings.shortBreakDuration, in: 1...30)
                                .foregroundStyle(DS.Colors.textPrimary)
                            Stepper("Long break: \(settings.longBreakDuration) min",
                                    value: $settings.longBreakDuration, in: 5...60)
                                .foregroundStyle(DS.Colors.textPrimary)
                        } header: {
                            sectionHeader("Custom Durations")
                        }
                        .listRowBackground(DS.Colors.cardBg)
                    }

                    // MARK: Ambient Sounds (Pro)
                    Section {
                        if storeKit.isPremium {
                            ForEach(AmbientSound.allCases) { sound in
                                ambientSoundRow(sound)
                            }
                        } else {
                            proLockedRow(
                                icon: "speaker.wave.2",
                                title: "Ambient sounds",
                                subtitle: "Library, rain, café, white noise"
                            )
                        }
                    } header: {
                        sectionHeader("Ambient Sounds")
                    }

                    // MARK: Behavior
                    Section {
                        Toggle(isOn: $settings.autoStartBreaks) {
                            Label("Auto-start breaks", systemImage: "arrow.trianglehead.clockwise")
                                .foregroundStyle(DS.Colors.textPrimary)
                        }
                        .tint(DS.Colors.focus)

                        Toggle(isOn: $settings.soundEnabled) {
                            Label("Sound effects", systemImage: "speaker.wave.1")
                                .foregroundStyle(DS.Colors.textPrimary)
                        }
                        .tint(DS.Colors.focus)

                        Toggle(isOn: $settings.notificationsEnabled) {
                            Label("Notifications", systemImage: "bell")
                                .foregroundStyle(DS.Colors.textPrimary)
                        }
                        .tint(DS.Colors.focus)
                        .onChange(of: settings.notificationsEnabled) { _, on in
                            if on { Task { await NotificationManager.shared.requestPermission() } }
                        }
                    } header: {
                        sectionHeader("Behavior")
                    }

                    // MARK: Weekly Goal
                    Section {
                        Stepper(
                            "Goal: \(formatGoal(settings.weeklyFocusGoalMinutes))",
                            value: $settings.weeklyFocusGoalMinutes,
                            in: 60...3000,
                            step: 60
                        )
                        .foregroundStyle(DS.Colors.textPrimary)
                    } header: {
                        sectionHeader("Weekly Focus Goal")
                    }

                    // MARK: Pro
                    if !storeKit.isPremium {
                        Section {
                            Button {
                                showingPaywall = true
                            } label: {
                                HStack(spacing: DS.Spacing.sm) {
                                    Image(systemName: "sparkles")
                                        .foregroundStyle(DS.Colors.focus)
                                    Text("Unlock Pro")
                                        .foregroundStyle(DS.Colors.textPrimary)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                        .foregroundStyle(DS.Colors.textTertiary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .listRowBackground(DS.Colors.focus.opacity(0.08))
                    } else {
                        Section {
                            HStack(spacing: DS.Spacing.sm) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(DS.Colors.shortBreak)
                                Text("Pro active")
                                    .foregroundStyle(DS.Colors.textPrimary)
                            }
                        }
                        .listRowBackground(DS.Colors.cardBg)
                    }

                    // MARK: About
                    Section {
                        Button("Restore purchases") {
                            Task {
                                await storeKit.restorePurchases()
                                restoreMessage = storeKit.isPremium
                                    ? "Purchases restored successfully."
                                    : "No purchases found."
                                showRestoreAlert = true
                            }
                        }
                        .foregroundStyle(DS.Colors.textSecondary)

                        HStack {
                            Text("Version")
                                .foregroundStyle(DS.Colors.textSecondary)
                            Spacer()
                            Text("1.0.0")
                                .foregroundStyle(DS.Colors.textTertiary)
                        }

                        if let url = URL(string: "https://orca-ai-admin.github.io/app-legal/pomodoroflow/privacy") {
                            Link("Privacy Policy", destination: url)
                                .foregroundStyle(DS.Colors.textSecondary)
                        }

                        Button {
                            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                                SKStoreReviewController.requestReview(in: scene)
                            }
                        } label: {
                            Label("Rate PomodoroFlow", systemImage: "star")
                                .foregroundStyle(DS.Colors.textSecondary)
                        }
                    } header: {
                        sectionHeader("About")
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Settings")
            .toolbarBackground(DS.Colors.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showingPaywall) { PaywallView() }
        .alert("Purchases", isPresented: $showRestoreAlert) {
            Button("OK") {}
        } message: {
            Text(restoreMessage)
        }
    }

    // MARK: - Rows

    private func presetRow(_ preset: TimerPreset) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                settings.selectedPreset = preset
            }
        } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: preset.icon)
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(
                        settings.selectedPreset == preset
                            ? DS.Colors.focus
                            : DS.Colors.textSecondary
                    )
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text(preset.rawValue)
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text(preset.description)
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textTertiary)
                }
                Spacer()
                if settings.selectedPreset == preset {
                    Image(systemName: "checkmark")
                        .foregroundStyle(DS.Colors.focus)
                        .font(.system(size: 13, weight: .medium))
                }
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(
            settings.selectedPreset == preset
                ? DS.Colors.focus.opacity(0.08)
                : DS.Colors.cardBg
        )
    }

    private var customPresetRow: some View {
        Button {
            withAnimation { settings.selectedPreset = .custom }
        } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: TimerPreset.custom.icon)
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(
                        settings.selectedPreset == .custom
                            ? DS.Colors.focus
                            : DS.Colors.textSecondary
                    )
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Custom")
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textPrimary)
                    Text("Set your own focus/break times")
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textTertiary)
                }
                Spacer()
                if settings.selectedPreset == .custom {
                    Image(systemName: "checkmark")
                        .foregroundStyle(DS.Colors.focus)
                        .font(.system(size: 13, weight: .medium))
                }
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(
            settings.selectedPreset == .custom
                ? DS.Colors.focus.opacity(0.08)
                : DS.Colors.cardBg
        )
    }

    private func ambientSoundRow(_ sound: AmbientSound) -> some View {
        Button {
            settings.ambientSound = sound
        } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: sound.icon)
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(
                        settings.ambientSound == sound
                            ? DS.Colors.shortBreak
                            : DS.Colors.textSecondary
                    )
                    .frame(width: 24)
                Text(sound.rawValue)
                    .font(DS.Typography.subheadline)
                    .foregroundStyle(DS.Colors.textPrimary)
                Spacer()
                if settings.ambientSound == sound {
                    Image(systemName: "checkmark")
                        .foregroundStyle(DS.Colors.shortBreak)
                        .font(.system(size: 13, weight: .medium))
                }
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(
            settings.ambientSound == sound
                ? DS.Colors.shortBreak.opacity(0.06)
                : DS.Colors.cardBg
        )
    }

    private func proLockedRow(icon: String, title: String, subtitle: String) -> some View {
        Button { showingPaywall = true } label: {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .light))
                    .foregroundStyle(DS.Colors.textTertiary)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(DS.Typography.subheadline)
                        .foregroundStyle(DS.Colors.textSecondary)
                    Text(subtitle)
                        .font(DS.Typography.caption)
                        .foregroundStyle(DS.Colors.textTertiary)
                }
                Spacer()
                Image(systemName: "lock")
                    .font(.system(size: 12, weight: .light))
                    .foregroundStyle(DS.Colors.focus.opacity(0.6))
            }
        }
        .buttonStyle(.plain)
        .listRowBackground(DS.Colors.cardBg)
    }

    // MARK: - Helpers

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.caption)
            .foregroundStyle(DS.Colors.textTertiary)
            .textCase(.uppercase)
    }

    private func formatGoal(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        if m == 0 { return "\(h)h/week" }
        return "\(h)h \(m)m/week"
    }
}
