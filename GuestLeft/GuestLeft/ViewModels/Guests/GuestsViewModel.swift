import SwiftUI
import Observation

@Observable
final class GuestsViewModel {
    struct Seat: Identifiable {
        let id: Int
        let guest: Guest?
    }

    var editor: EditorRoute?
    var detail: ItemRoute?
    var notice: Notice?

    @ObservationIgnored private let store = LeftoverStore.shared

    var night: Night {
        store.night
    }

    var guests: [Guest] {
        store.guests.sorted { $0.createdAt < $1.createdAt }
    }

    var subtitle: String {
        "\(guests.count) of \(night.seats) seats · \(night.date.shortDay)"
    }

    var seats: [Seat] {
        let list = guests
        let count = min(max(night.seats, list.count), 16)
        return (0..<count).map { index in
            Seat(id: index, guest: index < list.count ? list[index] : nil)
        }
    }

    func position(of seat: Seat, in size: CGSize) -> CGPoint {
        let count = Double(max(seats.count, 1))
        let angle = -Double.pi / 2 + Double(seat.id) / count * 2 * Double.pi
        let rx = size.width / 2 - 30
        let ry = size.height / 2 - 30
        return CGPoint(x: size.width / 2 + CGFloat(cos(angle)) * rx, y: size.height / 2 + CGFloat(sin(angle)) * ry)
    }

    func portions(of guest: Guest) -> Int {
        store.handoffs(forGuest: guest.id).reduce(0) { $0 + $1.portions }
    }

    func dishCount(of guest: Guest) -> Int {
        Set(store.handoffs(forGuest: guest.id).map(\.dishID)).count
    }

    func tinsOut(of guest: Guest) -> Int {
        store.tins(forGuest: guest.id).filter { !$0.isBack }.count
    }

    func tinsText(of guest: Guest) -> String {
        let count = tinsOut(of: guest)
        return count == 1 ? "1 tin out" : "\(count) tins out"
    }

    var guestCount: String {
        guests.count == 1 ? "1 guest" : "\(guests.count) guests"
    }

    func summary(of guest: Guest) -> String {
        let portions = portions(of: guest)
        let dishes = dishCount(of: guest)
        guard portions > 0 else { return "Nothing taken yet" }
        return "\(portions) \(portions == 1 ? "portion" : "portions") from \(dishes) \(dishes == 1 ? "dish" : "dishes")"
    }

    func add() {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: nil)
    }

    func open(_ guest: Guest) {
        SoundPlayer.shared.play(.tap)
        detail = ItemRoute(id: guest.id)
    }

    func tap(_ seat: Seat) {
        if let guest = seat.guest {
            open(guest)
        } else {
            add()
        }
    }
}
