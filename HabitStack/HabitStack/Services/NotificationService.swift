import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    func scheduleReminder(for habit: Habit) {
        guard let time = habit.reminderTime else { return }
        let center = UNUserNotificationCenter.current()

        // Remove existing notifications for this habit
        center.removePendingNotificationRequests(
            withIdentifiers: [habit.id.uuidString]
        )

        let content = UNMutableNotificationContent()
        content.title = "Time for \(habit.name)"
        content.body  = habit.currentStreak > 0
            ? "Keep your \(habit.currentStreak)-day streak alive! 🔥"
            : "Start building your habit today!"
        content.sound = .default

        let components = Calendar.current.dateComponents([.hour, .minute], from: time)

        // Schedule per habit frequency
        switch habit.frequency {
        case .daily:
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request = UNNotificationRequest(
                identifier: habit.id.uuidString,
                content: content,
                trigger: trigger
            )
            center.add(request)

        case .weekdays:
            for weekday in 2...6 { // Mon–Fri
                var dc = components
                dc.weekday = weekday
                let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
                let request = UNNotificationRequest(
                    identifier: "\(habit.id.uuidString)_\(weekday)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }

        case .custom:
            for day in habit.customDays {
                var dc = components
                dc.weekday = day + 1 // UNCalendar is 1-indexed Sun=1
                let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
                let request = UNNotificationRequest(
                    identifier: "\(habit.id.uuidString)_\(day)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    func cancelReminder(for habit: Habit) {
        let center = UNUserNotificationCenter.current()
        let ids = [habit.id.uuidString] +
            (0...6).map { "\(habit.id.uuidString)_\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
