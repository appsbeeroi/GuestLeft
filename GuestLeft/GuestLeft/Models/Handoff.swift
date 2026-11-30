import Foundation

struct Handoff: Identifiable, Codable, Equatable {
    var id = UUID()
    var dishID: UUID
    var guestID: UUID
    var portions: Int
    var date: Date
    var isSample: Bool = false
}
