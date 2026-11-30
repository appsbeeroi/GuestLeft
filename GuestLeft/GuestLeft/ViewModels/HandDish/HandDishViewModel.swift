import SwiftUI
import Observation

@Observable
final class HandDishViewModel {
    let mode: HandMode
    var guestID: UUID?
    var dishID: UUID?
    var portions = 1
    var date = Date().startOfDay
    var inTin = false
    var returnBy = Date().startOfDay.adding(days: 7)
    var newGuest = ""
    var notice: Notice?
    var didFinish = false

    @ObservationIgnored private let store = LeftoverStore.shared

    init(mode: HandMode) {
        self.mode = mode
        switch mode {
        case .fromDish(let id):
            dishID = id
            guestID = LeftoverStore.shared.guests.first?.id
        case .toGuest(let id):
            guestID = id
            dishID = LeftoverStore.shared.queue.first?.id
        }
    }

    var isFromDish: Bool {
        if case .fromDish = mode { return true }
        return false
    }

    var dish: Dish? {
        store.dish(dishID)
    }

    var guest: Guest? {
        store.guest(guestID)
    }

    var guests: [Guest] {
        store.guests.sorted { $0.createdAt < $1.createdAt }
    }

    var dishes: [Dish] {
        store.queue
    }

    var available: Int {
        dish?.home ?? 0
    }

    var portionRange: ClosedRange<Int> {
        1...max(1, available)
    }

    var headline: String {
        if isFromDish {
            return dish.map { "From \($0.name)" } ?? "Pick a dish"
        }
        return guest.map { "To \($0.name)" } ?? "Pick a guest"
    }

    var caption: String {
        "\(available) \(available == 1 ? "portion" : "portions") still home"
    }

    func photo(for dish: Dish) -> UIImage? {
        PhotoStore.shared.image(named: dish.photo)
    }

    func pickGuest(_ guest: Guest) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) { guestID = guest.id }
    }

    func pickDish(_ dish: Dish) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) {
            dishID = dish.id
            portions = min(portions, max(1, dish.home))
        }
    }

    func addGuest() {
        let name = newGuest.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            return
        }
        let guest = Guest(name: name, ornament: Ornament.allCases[store.guests.count % Ornament.allCases.count])
        store.saveGuest(guest)
        SoundPlayer.shared.play(.save)
        withAnimation(.soft) {
            guestID = guest.id
            newGuest = ""
        }
    }

    func limitReached() {
        SoundPlayer.shared.play(.nudge)
        notice = Notice(art: .sealDrying, title: "Not enough left", message: "Only \(available) \(available == 1 ? "portion is" : "portions are") still at home.")
    }

    func confirm() {
        guard let guestID else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artOrnamentGrape, title: "Who is taking it?", message: "Pick a guest or add a new one first.")
            return
        }
        guard let dishID, available > 0 else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artPlate, title: "Pick a dish", message: "Choose a dish that still has portions at home.")
            return
        }
        guard portions <= available else {
            limitReached()
            return
        }
        store.hand(dishID: dishID, guestID: guestID, portions: portions, date: date, withTin: inTin, returnBy: inTin ? returnBy : nil)
        SoundPlayer.shared.play(.sent)
        didFinish = true
    }
}
