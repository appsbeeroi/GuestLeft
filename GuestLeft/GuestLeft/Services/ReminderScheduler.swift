import Foundation
import UserNotifications

final class ReminderScheduler {
    static let shared = ReminderScheduler()

    private let center = UNUserNotificationCenter.current()
    private let prefix = "guestleft.dish."
    private let tinPrefix = "guestleft.tin."

    func requestAccess() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func refresh(dishes: [Dish], tins: [Tin], enabled: Bool, hour: Int) {
        let prefixes = [prefix, tinPrefix]
        let fresh = enabled ? requests(dishes: dishes, tins: tins, hour: hour) : []
        center.getPendingNotificationRequests { [center] pending in
            let ours = pending.map(\.identifier).filter { name in prefixes.contains { name.hasPrefix($0) } }
            center.removePendingNotificationRequests(withIdentifiers: ours)
            for request in fresh {
                center.add(request)
            }
        }
    }

    private func requests(dishes: [Dish], tins: [Tin], hour: Int) -> [UNNotificationRequest] {
        let now = Date()
        let calendar = Calendar.current
        let sound = UNNotificationSound(named: UNNotificationSoundName("reminder.caf"))
        var result: [UNNotificationRequest] = []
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
            content.sound = sound
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            result.append(UNNotificationRequest(identifier: prefix + dish.id.uuidString, content: content, trigger: trigger))
        }
        for tin in tins where !tin.isBack {
            guard let returnBy = tin.returnBy,
                  let fire = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: returnBy),
                  fire > now else { continue }
            let content = UNMutableNotificationContent()
            content.title = "A tin is due back"
            content.body = "\(tin.label) was meant to come back today."
            content.sound = sound
            let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            result.append(UNNotificationRequest(identifier: tinPrefix + tin.id.uuidString, content: content, trigger: trigger))
        }
        return result
    }
}
