import SwiftUI

struct Guest: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var note: String = ""
    var ornament: Ornament
    var isSample: Bool = false
    var createdAt = Date()

    var initial: String {
        name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "?"
    }
}

enum Ornament: String, Codable, CaseIterable, Identifiable {
    case candy
    case grape
    case gold
    case frost

    var id: String { rawValue }

    var art: ImageResource {
        switch self {
        case .candy: .artOrnamentCandy
        case .grape: .artOrnamentGrape
        case .gold: .artOrnamentGold
        case .frost: .artOrnamentFrost
        }
    }

    var title: String {
        switch self {
        case .candy: "Candy"
        case .grape: "Grape"
        case .gold: "Gold"
        case .frost: "Frost"
        }
    }
}
