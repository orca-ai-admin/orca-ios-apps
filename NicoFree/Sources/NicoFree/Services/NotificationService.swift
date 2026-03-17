import UserNotifications
import Foundation

final class NotificationService {
    private let center = UNUserNotificationCenter.current()

    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Notification permission error: \(error)")
            return false
        }
    }

    func scheduleMilestoneNotifications(for quitDate: Date) {
        cancelAll()

        let milestones = HealthMilestones.all
        for milestone in milestones {
            let fireDate = quitDate.addingTimeInterval(milestone.timeInterval)
            guard fireDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "Milestone: \(milestone.icon) \(milestone.title)"
            content.body = milestone.description
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: fireDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "milestone-\(milestone.id)",
                content: content,
                trigger: trigger
            )

            center.add(request) { error in
                if let error = error {
                    print("Failed to schedule notification: \(error)")
                }
            }
        }

        scheduleEncouragementNotifications(from: quitDate)
    }

    func cancelAll() {
        center.removeAllPendingNotificationRequests()
    }

    private func scheduleEncouragementNotifications(from quitDate: Date) {
        let messages = [
            (days: 1, title: "Day 1 Done! 💪", body: "You made it through the hardest day. Keep going!"),
            (days: 3, title: "3 Days Strong! 🌱", body: "The worst withdrawal is behind you now."),
            (days: 7, title: "One Week Smoke-Free! 🎉", body: "You've completed a full week without cigarettes!"),
            (days: 30, title: "30 Days Free! 🏆", body: "A full month without smoking. You're incredible!"),
        ]

        for message in messages {
            let fireDate = quitDate.addingTimeInterval(Double(message.days) * 86400)
            guard fireDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = message.title
            content.body = message.body
            content.sound = .default

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour],
                from: fireDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "encouragement-day-\(message.days)",
                content: content,
                trigger: trigger
            )

            center.add(request) { error in
                if let error = error {
                    print("Failed to schedule encouragement notification: \(error)")
                }
            }
        }
    }
}
