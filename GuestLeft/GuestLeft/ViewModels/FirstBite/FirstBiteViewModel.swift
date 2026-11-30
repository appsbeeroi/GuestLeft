import SwiftUI
import Observation

@Observable
final class FirstBiteViewModel {
    var planDay = Date().startOfDay.adding(days: 1)
    var slots: [UUID?] = [nil, nil, nil]
    var picking: SlotRoute?
    var notice: Notice?

    @ObservationIgnored private let store = LeftoverStore.shared

    var queue: [Dish] {
        store.queue
    }

    var urgent: Int {
        queue.filter { $0.daysLeft <= 0 || $0.freshness == .today }.count
    }

    var subtitle: String {
        guard !queue.isEmpty else { return "Nothing needs rescuing" }
        return urgent > 0 ? "\(urgent) \(urgent == 1 ? "dish needs" : "dishes need") you today" : "\(queue.count) in line, none urgent"
    }

    var plans: [TomorrowPlate] {
        store.plates.filter { $0.day >= Date().startOfDay }.sorted { $0.day < $1.day }
    }

    var dayOptions: [Date] {
        (0..<4).map { Date().startOfDay.adding(days: $0) }
    }

    func dayTitle(_ day: Date) -> String {
        day.relativeDay
    }

    func photo(for dish: Dish) -> UIImage? {
        PhotoStore.shared.image(named: dish.photo)
    }

    func stubTop(_ dish: Dish) -> String {
        switch dish.daysLeft {
        case ..<0: "!"
        case 0: "0"
        default: "\(dish.daysLeft)"
        }
    }

    func stubBottom(_ dish: Dish) -> String {
        switch dish.daysLeft {
        case ..<0: "past date"
        case 0: "today"
        case 1: "day left"
        default: "days left"
        }
    }

    func stubTint(_ dish: Dish) -> Color {
        switch dish.daysLeft {
        case ..<1: .berry
        case 1: .gold
        default: .spruce
        }
    }

    func seal(for dish: Dish) -> ImageResource? {
        switch dish.freshness {
        case .good: nil
        case .drying: .sealDrying
        case .today: .sealToday
        }
    }

    func icon(for freshness: Freshness) -> ImageResource {
        switch freshness {
        case .good: .markCheck
        case .drying: .markHourglass
        case .today: .markClock
        }
    }

    func tint(for freshness: Freshness) -> Color {
        switch freshness {
        case .good: .spruce
        case .drying: .gold
        case .today: .candy
        }
    }

    func canRaise(_ dish: Dish) -> Bool {
        queue.first?.id != dish.id
    }

    func setFreshness(_ dish: Dish, _ value: Freshness) {
        SoundPlayer.shared.play(value == .good ? .toggle : .lift)
        withAnimation(.soft) {
            store.setFreshness(dish.id, value)
        }
    }

    func raise(_ dish: Dish) {
        SoundPlayer.shared.play(.lift)
        withAnimation(.bouncy) {
            store.raise(dish.id)
        }
    }

    func eatOne(_ dish: Dish) {
        let last = dish.home == 1
        withAnimation(.bouncy) {
            store.eatOne(dish.id)
        }
        SoundPlayer.shared.play(last ? .ate : .bite)
    }

    func slotDish(_ index: Int) -> Dish? {
        store.dish(slots[index])
    }

    func pickDay(_ day: Date) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) { planDay = day }
    }

    func pick(_ index: Int) {
        SoundPlayer.shared.play(.tap)
        picking = SlotRoute(id: index)
    }

    func choose(_ dish: Dish, for index: Int) {
        SoundPlayer.shared.play(.lift)
        withAnimation(.bouncy) {
            slots[index] = dish.id
        }
        picking = nil
    }

    func clear(_ index: Int) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.bouncy) {
            slots[index] = nil
        }
        picking = nil
    }

    func savePlan() {
        guard slots.contains(where: { $0 != nil }) else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artPlate, title: "The plate is empty", message: "Tap a slice of the plate and pick a dish for it.")
            return
        }
        store.savePlate(TomorrowPlate(day: planDay, slots: slots))
        SoundPlayer.shared.play(.plan)
        withAnimation(.bouncy) {
            slots = [nil, nil, nil]
        }
        notice = Notice(art: .sealToday, title: "Plate is planned", message: "\(planDay.relativeDay) starts with your leftovers.")
    }

    func names(of plan: TomorrowPlate) -> [String] {
        plan.slots.compactMap { store.dish($0)?.name }
    }

    func deletePlan(_ plan: TomorrowPlate) {
        SoundPlayer.shared.play(.delete)
        withAnimation(.soft) {
            store.deletePlate(plan.id)
        }
    }
}
