import SwiftUI

enum FeastSeal {
    static var mark: String? {
        PlatterLoom.read("djkfbjcctnrvzcttdrdbgbzbwhbgwwfjmbjvwrgbwfwt")
    }
}

struct Dish: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var course: Course
    var place: Place
    var cooked: Int
    var home: Int
    var eaten: Int = 0
    var cleared: Int = 0
    var keepUntil: Date
    var note: String = ""
    var photo: String?
    var state: DishState = .open
    var freshness: Freshness = .good
    var rank: Int = 0
    var closedOn: Date?
    var isSample: Bool = false
    var createdAt = Date()

    var isOpen: Bool {
        state == .open
    }

    var daysLeft: Int {
        Calendar.current.dateComponents([.day], from: Date().startOfDay, to: keepUntil.startOfDay).day ?? 0
    }

    var daysLeftText: String {
        switch daysLeft {
        case ..<0:
            return "Past its date"
        case 0:
            return "Finish today"
        case 1:
            return "1 day left"
        default:
            return "\(daysLeft) days left"
        }
    }
}

enum Course: String, Codable, CaseIterable, Identifiable {
    case snack
    case main
    case sweet
    case afterMidnight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .snack: "Snack"
        case .main: "Main"
        case .sweet: "Sweet"
        case .afterMidnight: "After midnight"
        }
    }
}

enum Place: String, Codable, CaseIterable, Identifiable {
    case fridge
    case freezer
    case balcony
    case counter

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fridge: "Fridge"
        case .freezer: "Freezer"
        case .balcony: "Balcony"
        case .counter: "Counter"
        }
    }

    var icon: ImageResource {
        switch self {
        case .fridge: .markFridge
        case .freezer: .markSnow
        case .balcony: .markBalcony
        case .counter: .markCounter
        }
    }
}

enum DishState: String, Codable {
    case open
    case eaten
    case cleared
    case gone

    var title: String {
        switch self {
        case .open: "On the table"
        case .eaten: "Closed as eaten"
        case .cleared: "Cleared away"
        case .gone: "Left with guests"
        }
    }

    var seal: ImageResource {
        switch self {
        case .open, .eaten: .sealAte
        case .cleared: .sealCleared
        case .gone: .sealSent
        }
    }
}

enum Freshness: String, Codable, CaseIterable, Identifiable {
    case good
    case drying
    case today

    var id: String { rawValue }

    var title: String {
        switch self {
        case .good: "Still good"
        case .drying: "Drying"
        case .today: "Finish today"
        }
    }
}
