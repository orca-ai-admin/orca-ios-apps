import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }

    func scheduleReminders(startHour: Int, endHour: Int, intervalHours: Int) async {
        let center = UNUserNotificationCenter.current()
        // Remove ALL existing HydroLog reminders before scheduling a fresh set.
        // Removing only the new-schedule IDs would leave stale notifications from
        // a previous schedule (e.g., changing from 2h to 3h interval).
        center.removeAllPendingNotificationRequests()

        var hour = startHour
        while hour <= endHour {
            let content = UNMutableNotificationContent()
            content.title = "Time to hydrate!"
            content.body = "Log a glass of water to stay on track with your goal."
            content.sound = .default

            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let identifier = "hydrolog.reminder.\(hour)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

            try? await center.add(request)
            hour += intervalHours
        }
    }

    func cancelAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }


}
