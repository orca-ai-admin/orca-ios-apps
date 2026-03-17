// TimerViewModel.swift — PomodoroFlow
import Foundation
import Observation
import SwiftData
import WidgetKit
import UIKit

enum TimerState {
    case idle
    case running
    case paused
    case finished
}

@Observable
final class TimerViewModel {
    // MARK: - Published State
    var currentSessionType: SessionType = .work
    var timerState: TimerState = .idle
    var taskLabel: String = ""
    var secondsRemaining: Int = 25 * 60
    var totalSeconds: Int = 25 * 60

    /// How many work sessions completed in the current "set" (resets after long break)
    var sessionInSet: Int = 0           // 1-based current session (e.g. 3)
    let sessionsPerSet: Int = 4         // total sessions before long break

    /// Total completed work sessions today
    var completedSessionsToday: Int = 0

    var showingPaywall = false

    private var timer: Timer?
    private var modelContext: ModelContext?

    // MARK: - Computed

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(secondsRemaining) / Double(totalSeconds)
    }

    var timeString: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    /// "Session 3 of 4" label for display
    var sessionCounterLabel: String {
        let current = min(sessionInSet + 1, sessionsPerSet)
        return "Session \(current) of \(sessionsPerSet)"
    }

    var sessionTypeColor: Color {
        currentSessionType.zenColor
    }

    // MARK: - Setup

    func setup(modelContext: ModelContext) {
        self.modelContext = modelContext
        if timerState == .idle || timerState == .finished {
            resetToCurrentSettings()
        }
        updateTodayCount()
    }

    // MARK: - Controls

    func start() {
        guard timerState != .running else { return }
        timerState = .running
        AudioManager.shared.playStartSound()
        scheduleTimer()
        // Start ambient sound on focus sessions
        if currentSessionType == .work {
            AudioManager.shared.startAmbient(AppSettings.shared.ambientSound)
        }
    }

    func pause() {
        guard timerState == .running else { return }
        timerState = .paused
        timer?.invalidate()
        timer = nil
        AudioManager.shared.pauseAmbient()
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        timerState = .idle
        AudioManager.shared.stopAmbient()
        resetToCurrentSettings()
    }

    func skipToNext() {
        timer?.invalidate()
        timer = nil
        AudioManager.shared.stopAmbient()
        // Save as interrupted if in a work session
        if currentSessionType == .work {
            saveSession(completed: false, interrupted: true)
            updateTodayCount()
        }
        advanceSession(completed: false)
    }

    // MARK: - Timer Tick

    private func scheduleTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.secondsRemaining > 0 {
                self.secondsRemaining -= 1
            } else {
                self.sessionCompleted()
            }
        }
    }

    private func sessionCompleted() {
        timer?.invalidate()
        timer = nil
        timerState = .finished
        AudioManager.shared.stopAmbient()

        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        if currentSessionType == .work {
            AudioManager.shared.playSessionCompleteSound()
            sessionInSet += 1
            saveSession(completed: true, interrupted: false)
            updateTodayCount()
            updateWidgetData()
        } else {
            AudioManager.shared.playBreakCompleteSound()
        }

        let next = nextSessionType()
        NotificationManager.shared.scheduleSessionCompleteNotification(
            sessionType: currentSessionType,
            nextType: next
        )

        if AppSettings.shared.autoStartBreaks {
            advanceSession(completed: true)
            start()
        }
    }

    private func advanceSession(completed: Bool) {
        currentSessionType = nextSessionType()
        resetToCurrentSettings()
        timerState = .idle
    }

    private func nextSessionType() -> SessionType {
        switch currentSessionType {
        case .work:
            if sessionInSet >= sessionsPerSet {
                return .longBreak
            }
            return .shortBreak
        case .shortBreak, .longBreak:
            if currentSessionType == .longBreak {
                sessionInSet = 0  // reset set counter after long break
            }
            return .work
        }
    }

    private func resetToCurrentSettings() {
        let s = AppSettings.shared
        switch currentSessionType {
        case .work:       totalSeconds = s.workDuration * 60
        case .shortBreak: totalSeconds = s.shortBreakDuration * 60
        case .longBreak:  totalSeconds = s.longBreakDuration * 60
        }
        secondsRemaining = totalSeconds
    }

    // MARK: - Persistence

    private func saveSession(completed: Bool, interrupted: Bool) {
        guard let ctx = modelContext else { return }
        let session = PomodoroSession(
            taskLabel:       taskLabel.isEmpty ? "Focus Session" : taskLabel,
            date:            Date(),
            durationMinutes: AppSettings.shared.workDuration,
            sessionType:     .work,
            completed:       completed,
            interrupted:     interrupted
        )
        ctx.insert(session)
        try? ctx.save()
    }

    func updateTodayCount() {
        guard let ctx = modelContext else { return }
        let calendar = Calendar.current
        let start    = calendar.startOfDay(for: Date())
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return }

        let descriptor = FetchDescriptor<PomodoroSession>(
            predicate: #Predicate { s in
                s.date >= start && s.date < end
                    && s.completed == true
                    && s.sessionTypeRaw == "work"
            }
        )
        if let sessions = try? ctx.fetch(descriptor) {
            completedSessionsToday = sessions.count
        }
    }

    private func updateWidgetData() {
        let defaults = UserDefaults(suiteName: "group.com.pomodoroflow")
        defaults?.set(completedSessionsToday, forKey: "todaySessionCount")
        defaults?.set(taskLabel.isEmpty ? "Focus Session" : taskLabel, forKey: "lastTaskLabel")
        defaults?.set(completedSessionsToday, forKey: "currentStreak") // simplified streak
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// Re-export Color so TimerViewModel can reference sessionTypeColor
import SwiftUI
