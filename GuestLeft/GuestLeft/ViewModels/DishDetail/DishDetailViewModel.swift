import SwiftUI
import Observation

@Observable
final class DishDetailViewModel {
    struct Line: Identifiable {
        let id: UUID
        let guest: String
        let ornament: Ornament
        let portions: Int
        let date: Date
    }

    enum Dot {
        case home
        case sent
        case eaten
        case cleared

        var color: Color {
            switch self {
            case .home: .candy
            case .sent: .grape
            case .eaten: .gold
            case .cleared: .muted
            }
        }
    }

    let dishID: UUID
    var editor: EditorRoute?
    var handing: HandRoute?
    var notice: Notice?
    var shouldClose = false

    @ObservationIgnored private let store = LeftoverStore.shared

    init(dishID: UUID) {
        self.dishID = dishID
    }

    var dish: Dish? {
        store.dish(dishID)
    }

    var photo: UIImage? {
        PhotoStore.shared.image(named: dish?.photo)
    }

    var sent: Int {
        store.sent(from: dishID)
    }

    var sentText: String {
        sent == 1 ? "1 portion" : "\(sent) portions"
    }

    var dots: [Dot] {
        guard let dish else { return [] }
        let parts: [(Dot, Int)] = [(.home, dish.home), (.sent, sent), (.eaten, dish.eaten), (.cleared, dish.cleared)]
        return Array(parts.flatMap { Array(repeating: $0.0, count: $0.1) }.prefix(36))
    }

    var lines: [Line] {
        store.handoffs(forDish: dishID).map { handoff in
            let guest = store.guest(handoff.guestID)
            return Line(id: handoff.id, guest: guest?.name ?? "Guest", ornament: guest?.ornament ?? .grape, portions: handoff.portions, date: handoff.date)
        }
    }

    var tins: [Tin] {
        store.tins(forDish: dishID)
    }

    var daysTint: Color {
        guard let dish else { return .creamDim }
        switch dish.daysLeft {
        case ..<1: return .berry
        case 1: return .gold
        default: return .creamDim
        }
    }

    func holder(of tin: Tin) -> String {
        store.guest(tin.holderID)?.name ?? "With us"
    }

    func freshnessIcon(_ freshness: Freshness) -> ImageResource {
        switch freshness {
        case .good: .markCheck
        case .drying: .markHourglass
        case .today: .markClock
        }
    }

    func freshnessTint(_ freshness: Freshness) -> Color {
        switch freshness {
        case .good: .spruce
        case .drying: .gold
        case .today: .candy
        }
    }

    func eatOne() {
        guard let dish, dish.home > 0 else { return }
        withAnimation(.bouncy) {
            store.eatOne(dishID)
        }
        if dish.home == 1 {
            SoundPlayer.shared.play(.ate)
            notice = Notice(art: .sealAte, title: "Plate is empty", message: "The last portion is gone. The dish is closed as eaten.")
        } else {
            SoundPlayer.shared.play(.bite)
        }
    }

    func closeAsEaten() {
        guard let dish else { return }
        notice = Notice(art: .sealAte, title: "Close as eaten?", message: "\(dish.home) \(dish.home == 1 ? "portion" : "portions") of \(dish.name) will count as eaten at home.", confirm: "Close as eaten", kind: .candy, cancel: "Not yet") { [weak self] in
            guard let self else { return }
            withAnimation(.soft) { self.store.close(self.dishID, as: .eaten) }
            SoundPlayer.shared.play(.ate)
        }
    }

    func clearAway() {
        guard let dish else { return }
        notice = Notice(art: .sealCleared, title: "Clear it away?", message: "\(dish.home) \(dish.home == 1 ? "portion" : "portions") will be marked as cleared. Nobody will eat them.", confirm: "Clear away", kind: .danger, cancel: "Keep it") { [weak self] in
            guard let self else { return }
            withAnimation(.soft) { self.store.close(self.dishID, as: .cleared) }
            SoundPlayer.shared.play(.cleared)
        }
    }

    func hand() {
        guard let dish, dish.home > 0 else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .sealSent, title: "Nothing to hand over", message: "Every portion of this dish has already left the kitchen.")
            return
        }
        SoundPlayer.shared.play(.tap)
        handing = HandRoute(mode: .fromDish(dishID))
    }

    func setFreshness(_ freshness: Freshness) {
        SoundPlayer.shared.play(freshness == .good ? .toggle : .lift)
        withAnimation(.soft) {
            store.setFreshness(dishID, freshness)
        }
    }

    func edit() {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: dishID)
    }

    func reopen() {
        withAnimation(.soft) {
            store.reopen(dishID)
        }
        SoundPlayer.shared.play(.save)
    }

    func change(_ line: Line, by delta: Int) {
        if store.changeHandoff(line.id, by: delta) {
            SoundPlayer.shared.play(delta > 0 ? .sent : .tap)
        } else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .sealDrying, title: "Not enough left", message: "There are no more portions of this dish at home to hand over.")
        }
    }

    func remove(_ line: Line) {
        notice = Notice(art: .sealSent, title: "Take it back?", message: "\(line.portions) \(line.portions == 1 ? "portion" : "portions") will return to your kitchen count.", confirm: "Take it back", kind: .candy, cancel: "Leave it") { [weak self] in
            self?.store.removeHandoff(line.id)
            SoundPlayer.shared.play(.delete)
        }
    }

    func delete() {
        guard let dish else { return }
        notice = Notice(art: .sealCleared, title: "Delete \(dish.name)?", message: "Its handoffs disappear too. Tins stay on the shelf without a dish.", confirm: "Delete dish", kind: .danger, cancel: "Keep it") { [weak self] in
            guard let self else { return }
            self.store.deleteDish(self.dishID)
            SoundPlayer.shared.play(.delete)
            self.shouldClose = true
        }
    }
}
