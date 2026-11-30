import Foundation

struct LeftoverBook: Codable, Equatable {
    var night: Night
    var dishes: [Dish]
    var guests: [Guest]
    var handoffs: [Handoff]
    var tins: [Tin]
    var plates: [TomorrowPlate]

    static var empty: LeftoverBook {
        LeftoverBook(night: .newYear, dishes: [], guests: [], handoffs: [], tins: [], plates: [])
    }
}
