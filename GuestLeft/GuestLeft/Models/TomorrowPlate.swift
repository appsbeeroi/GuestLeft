import Foundation

struct TomorrowPlate: Identifiable, Codable, Equatable {
    var id = UUID()
    var day: Date
    var slots: [UUID?]
    var isSample: Bool = false
    var createdAt = Date()
}
