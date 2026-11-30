import Foundation

struct Tin: Identifiable, Codable, Equatable {
    var id = UUID()
    var label: String
    var dishID: UUID?
    var holderID: UUID?
    var photo: String?
    var returnBy: Date?
    var cameBack: Date?
    var note: String = ""
    var isSample: Bool = false
    var createdAt = Date()

    var isBack: Bool {
        cameBack != nil
    }

    var isOverdue: Bool {
        guard let returnBy, !isBack else { return false }
        return returnBy.startOfDay < Date().startOfDay
    }
}
