import Foundation

struct EditorRoute: Identifiable {
    let id = UUID()
    let itemID: UUID?
}

struct ItemRoute: Identifiable {
    let id: UUID
}

struct SlotRoute: Identifiable {
    let id: Int
}

enum HandMode: Equatable {
    case fromDish(UUID)
    case toGuest(UUID)
}

struct HandRoute: Identifiable {
    let id = UUID()
    let mode: HandMode
}
