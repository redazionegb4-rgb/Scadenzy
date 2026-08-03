import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()
    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func schedule(_ deadline: Deadline) {
        cancel(deadline: deadline)
        guard deadline.isActive else { return }

        for days in deadline.reminderDays {
            guard let fireDate = Calendar.current.date(byAdding: .day, value: -days, to: deadline.dueDate), fireDate > Date() else { continue }
            let content = UNMutableNotificationContent()
            content.title = days == 0 ? "Scadenza oggi" : "Scadenza in arrivo"
            content.body = "\(deadline.title) • \(deadline.amount.formatted(.currency(code: deadline.currencyCode)))"
            content.sound = .default
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let request = UNNotificationRequest(identifier: "\(deadline.id.uuidString)-\(days)", content: content, trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
            UNUserNotificationCenter.current().add(request)
        }
    }

    func cancel(deadline: Deadline) {
        let ids = deadline.reminderDays.map { "\(deadline.id.uuidString)-\($0)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }
}
