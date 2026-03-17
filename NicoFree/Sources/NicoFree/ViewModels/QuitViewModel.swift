import SwiftUI
import SwiftData
import Combine
import WidgetKit

@MainActor
final class QuitViewModel: ObservableObject {
    @Published var elapsedSeconds: TimeInterval = 0
    @Published var activeSession: QuitSession?

    private var timer: AnyCancellable?
    private let sharedDefaults = UserDefaults(suiteName: "group.com.orcaai.nicofree")

    var smokeFreeSeconds: TimeInterval {
        guard let session = activeSession else { return 0 }
        return max(Date().timeIntervalSince(session.quitDate), 0)
    }

    var smokeFreeDays: Int {
        Int(smokeFreeSeconds / 86400)
    }

    var hoursSince: Int {
        Int(smokeFreeSeconds / 3600)
    }

    var minutesSince: Int {
        Int(smokeFreeSeconds / 60)
    }

    var remainingHours: Int {
        Int(smokeFreeSeconds / 3600) % 24
    }

    var remainingMinutes: Int {
        Int(smokeFreeSeconds / 60) % 60
    }

    var remainingSeconds: Int {
        Int(smokeFreeSeconds) % 60
    }

    var moneySaved: Double {
        guard let session = activeSession else { return 0 }
        let days = smokeFreeSeconds / 86400
        let cigarettesPerPack = Double(session.packSize)
        let pricePerCigarette = session.packPrice / cigarettesPerPack
        return Double(session.cigarettesPerDay) * pricePerCigarette * days
    }

    var nextMilestone: HealthMilestone? {
        guard let session = activeSession else { return nil }
        return HealthMilestones.nextMilestone(since: session.quitDate)
    }

    var nextMilestoneProgress: Double {
        guard let session = activeSession, let next = nextMilestone else { return 0 }
        return next.progress(since: session.quitDate)
    }

    func startTimer(for session: QuitSession) {
        // FIX [BUG-015]: Cancel existing timer before starting a new one
        timer?.cancel()
        timer = nil
        self.activeSession = session
        elapsedSeconds = smokeFreeSeconds
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                self.elapsedSeconds = self.smokeFreeSeconds
                self.updateSharedDefaults()
            }
    }

    func stopTimer() {
        timer?.cancel()
        timer = nil
    }

    func resetWithCompassion(session: QuitSession, modelContext: ModelContext) {
        let streakDays = session.currentStreakDays
        if streakDays > session.longestStreakDays {
            session.longestStreakDays = streakDays
        }
        session.isActive = false

        let newSession = QuitSession(
            quitDate: Date(),
            cigarettesPerDay: session.cigarettesPerDay,
            packPrice: session.packPrice,
            packSize: session.packSize,
            motivation: session.motivation
        )
        modelContext.insert(newSession)
        startTimer(for: newSession)
        updateSharedDefaults()
    }

    private func updateSharedDefaults() {
        sharedDefaults?.set(smokeFreeDays, forKey: "daysSmokeFree")
        sharedDefaults?.set(moneySaved, forKey: "moneySaved")
        // FIX [BUG-003]: Reload widget timelines so widget shows fresh data immediately
        WidgetCenter.shared.reloadAllTimelines()
    }
}
