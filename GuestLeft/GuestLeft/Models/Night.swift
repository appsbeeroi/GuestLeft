import Foundation

struct Night: Codable, Equatable {
    var title: String
    var date: Date
    var seats: Int
    var host: String
    var isClosed: Bool

    static var newYear: Night {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: Date())
        let month = calendar.component(.month, from: Date())
        let eveYear = month >= 11 ? year : year - 1
        let eve = calendar.date(from: DateComponents(year: eveYear, month: 12, day: 31)) ?? Date()
        return Night(title: "New Year's Eve", date: eve, seats: 8, host: "", isClosed: false)
    }
}
