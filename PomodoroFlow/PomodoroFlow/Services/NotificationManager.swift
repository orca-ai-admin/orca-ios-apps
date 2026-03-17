// NotificationManager.swift — PomodoroFlow
import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            if granted {
                AppSettings.shared.notificationsEnabled = true
            }
        } catch {
            // Permission denied — non-fatal
        }
    }

    func scheduleSessionCompleteNotification(sessionType: SessionType, nextType: SessionType) {
        guard AppSettings.shared.notificationsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.sound = .default

        switch sessionType {
        case .work:
            content.title = "Focus session complete"
            content.body  = "Well done. Time for a \(nextType.displayName.lowercased())."
        case .shortBreak:
            content.title = "Break over"
            content.body  = "Ready to focus again?"
        case .longBreak:
            content.title = "Long break complete"
            content.body  = "Refreshed and ready. Back to work."
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request) { _ in }
    }

    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
