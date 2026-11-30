import Foundation
import UserNotifications

final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private let center = UNUserNotificationCenter.current()
    private let prefix = "guestleft.dish."

    func requestAccess() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func refresh(dishes: [Dish], enabled: Bool, hour: Int) {
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }
        let now = Date()
        let calendar = Calendar.current
        for dish in dishes where dish.isOpen && dish.home > 0 {
            let eve = dish.keepUntil.startOfDay.adding(days: -1)
            guard var fire = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: eve) else { continue }
            if fire <= now, let today = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: now), today > now, dish.keepUntil.startOfDay >= now.startOfDay {
                fire = today
            }
            guard fire > now else { continue }
            let content = UNMutableNotificationContent()
            content.title = "Check the cold"
            content.body = "\(dish.name): \(dish.home) \(dish.home == 1 ? "portion" : "portions") in the \(dish.place.title.lowercased()), best by \(dish.keepUntil.shortDay)."
            content.sound = UNNotificationSound(named: UNNotificationSoundName("reminder.caf"))
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            center.add(UNNotificationRequest(identifier: prefix + dish.id.uuidString, content: content, trigger: trigger))
        }
    }
}
