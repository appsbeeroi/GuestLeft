import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case table
    case guests
    case tins
    case firstBite
    case sideboard

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .table: "Table"
        case .guests: "Guests"
        case .tins: "Tins"
        case .firstBite: "First Bite"
        case .sideboard: "Sideboard"
        }
    }

    var icon: ImageResource {
        switch self {
        case .table: .tabTable
        case .guests: .tabGuests
        case .tins: .tabTins
        case .firstBite: .tabFirstBite
        case .sideboard: .tabSideboard
        }
    }

    var activeIcon: ImageResource {
        switch self {
        case .table: .tabTableFill
        case .guests: .tabGuestsFill
        case .tins: .tabTinsFill
        case .firstBite: .tabFirstBiteFill
        case .sideboard: .tabSideboardFill
        }
    }

    var tint: Color {
        switch self {
        case .table: .candy
        case .guests: .grape
        case .tins: .frost
        case .firstBite: .gold
        case .sideboard: .lilac
        }
    }

    var deepTint: Color {
        switch self {
        case .table: .berry
        case .guests: .plumRaised
        case .tins: .grape
        case .firstBite: .candy
        case .sideboard: .grape
        }
    }
}
