import Foundation

enum Sound: String, CaseIterable, Identifiable {
    case launch
    case tap
    case tab
    case page
    case save
    case delete
    case sent
    case tinHome
    case ate
    case cleared
    case notice
    case toggle
    case photo
    case nudge
    case plan
    case bite
    case lift

    var id: String { rawValue }

    var title: String {
        switch self {
        case .launch: "Opening chime"
        case .tap: "Soft taps"
        case .tab: "Garland switch"
        case .page: "Card turn"
        case .save: "Saved"
        case .delete: "Removed"
        case .sent: "Dish handed over"
        case .tinHome: "Tin came home"
        case .ate: "Closed as eaten"
        case .cleared: "Cleared away"
        case .notice: "Notices"
        case .toggle: "Switches"
        case .photo: "Photo taken"
        case .nudge: "Not enough left"
        case .plan: "Plate planned"
        case .bite: "One portion eaten"
        case .lift: "Raised in line"
        }
    }
}
