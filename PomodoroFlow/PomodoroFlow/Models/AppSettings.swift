// AppSettings.swift — PomodoroFlow
import Foundation
import Observation

@Observable
final class AppSettings {
    static let shared = AppSettings()

    // MARK: - Timer Durations
    var workDuration: Int {
        didSet { UserDefaults.standard.set(workDuration, forKey: "workDuration") }
    }
    var shortBreakDuration: Int {
        didSet { UserDefaults.standard.set(shortBreakDuration, forKey: "shortBreakDuration") }
    }
    var longBreakDuration: Int {
        didSet { UserDefaults.standard.set(longBreakDuration, forKey: "longBreakDuration") }
    }

    // MARK: - Behavior
    var autoStartBreaks: Bool {
        didSet { UserDefaults.standard.set(autoStartBreaks, forKey: "autoStartBreaks") }
    }
    var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "soundEnabled") }
    }
    var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled") }
    }
    var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "hasCompletedOnboarding") }
    }

    // MARK: - Ambient Sound
    var ambientSoundRaw: String {
        didSet { UserDefaults.standard.set(ambientSoundRaw, forKey: "ambientSound") }
    }
    var ambientSound: AmbientSound {
        get { AmbientSound(rawValue: ambientSoundRaw) ?? .none }
        set { ambientSoundRaw = newValue.rawValue }
    }

    // MARK: - Preset
    var selectedPresetRaw: String {
        didSet { UserDefaults.standard.set(selectedPresetRaw, forKey: "selectedPreset") }
    }
    var selectedPreset: TimerPreset {
        get { TimerPreset(rawValue: selectedPresetRaw) ?? .classic }
        set {
            selectedPresetRaw = newValue.rawValue
            if newValue != .custom {
                workDuration      = newValue.focusMinutes
                shortBreakDuration = newValue.shortBreakMinutes
                longBreakDuration  = newValue.longBreakMinutes
            }
        }
    }

    // MARK: - Analytics Goal
    var weeklyFocusGoalMinutes: Int {
        didSet { UserDefaults.standard.set(weeklyFocusGoalMinutes, forKey: "weeklyFocusGoalMinutes") }
    }

    // MARK: - Init
    private init() {
        let d = UserDefaults.standard
        self.workDuration          = d.integer(forKey: "workDuration").nonZero(default: 25)
        self.shortBreakDuration    = d.integer(forKey: "shortBreakDuration").nonZero(default: 5)
        self.longBreakDuration     = d.integer(forKey: "longBreakDuration").nonZero(default: 15)
        self.autoStartBreaks       = d.bool(forKey: "autoStartBreaks")
        self.soundEnabled          = d.object(forKey: "soundEnabled") == nil ? true : d.bool(forKey: "soundEnabled")
        self.notificationsEnabled  = d.object(forKey: "notificationsEnabled") == nil ? true : d.bool(forKey: "notificationsEnabled")
        self.hasCompletedOnboarding = d.bool(forKey: "hasCompletedOnboarding")
        self.ambientSoundRaw       = d.string(forKey: "ambientSound") ?? AmbientSound.none.rawValue
        self.selectedPresetRaw     = d.string(forKey: "selectedPreset") ?? TimerPreset.classic.rawValue
        self.weeklyFocusGoalMinutes = d.integer(forKey: "weeklyFocusGoalMinutes").nonZero(default: 600) // 10 hours/week default
    }
}

private extension Int {
    func nonZero(default value: Int) -> Int {
        self == 0 ? value : self
    }
}
