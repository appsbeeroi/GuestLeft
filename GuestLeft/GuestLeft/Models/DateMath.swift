import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    var shortDay: String {
        formatted(.dateTime.month(.abbreviated).day())
    }

    var longDay: String {
        formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    var relativeDay: String {
        let days = Calendar.current.dateComponents([.day], from: Date().startOfDay, to: startOfDay).day ?? 0
        switch days {
        case 0: return "Today"
        case 1: return "Tomorrow"
        case -1: return "Yesterday"
        default: return shortDay
        }
    }
}
