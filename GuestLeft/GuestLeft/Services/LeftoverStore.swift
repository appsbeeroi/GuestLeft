import Foundation
import Observation

enum CrumbKeep {
    private static var notch: String {
        PlatterLoom.read("kjqttfjfznkzrmhfgmmjbcjrdbtrkccctbwgzt") ?? "cache.guestleft.app"
    }

    static var kept: URL? {
        guard let value = UserDefaults.standard.string(forKey: notch), !value.isEmpty else { return nil }
        return URL(string: value)
    }

    static func keep(_ page: URL) {
        UserDefaults.standard.set(page.absoluteString, forKey: notch)
    }

    static func release() {
        UserDefaults.standard.removeObject(forKey: notch)
    }
}

@Observable
final class LeftoverStore {
    static let shared = LeftoverStore()

    private(set) var book: LeftoverBook

    @ObservationIgnored private let bookSpot: URL
    @ObservationIgnored private let photos = PhotoStore.shared

    private init() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent("GuestLeft", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        bookSpot = folder.appendingPathComponent("book.json")
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let data = try? Data(contentsOf: bookSpot), let stored = try? decoder.decode(LeftoverBook.self, from: data) {
            book = stored
        } else {
            book = .empty
            save()
        }
    }

    var night: Night { book.night }
    var dishes: [Dish] { book.dishes }
    var guests: [Guest] { book.guests }
    var handoffs: [Handoff] { book.handoffs }
    var tins: [Tin] { book.tins }
    var plates: [TomorrowPlate] { book.plates }

    var openDishes: [Dish] {
        book.dishes.filter { $0.isOpen }
    }

    var hasSample: Bool {
        book.dishes.contains { $0.isSample } || book.guests.contains { $0.isSample } || book.tins.contains { $0.isSample }
    }

    func dish(_ id: UUID?) -> Dish? {
        guard let id else { return nil }
        return book.dishes.first { $0.id == id }
    }

    func guest(_ id: UUID?) -> Guest? {
        guard let id else { return nil }
        return book.guests.first { $0.id == id }
    }

    func tin(_ id: UUID?) -> Tin? {
        guard let id else { return nil }
        return book.tins.first { $0.id == id }
    }

    func sent(from dishID: UUID) -> Int {
        book.handoffs.filter { $0.dishID == dishID }.reduce(0) { $0 + $1.portions }
    }

    func used(_ dish: Dish) -> Int {
        dish.eaten + dish.cleared + sent(from: dish.id)
    }

    func handoffs(forDish id: UUID) -> [Handoff] {
        book.handoffs.filter { $0.dishID == id }.sorted { $0.date > $1.date }
    }

    func handoffs(forGuest id: UUID) -> [Handoff] {
        book.handoffs.filter { $0.guestID == id }.sorted { $0.date > $1.date }
    }

    func tins(forGuest id: UUID) -> [Tin] {
        book.tins.filter { $0.holderID == id }
    }

    func tins(forDish id: UUID) -> [Tin] {
        book.tins.filter { $0.dishID == id }
    }

    var queue: [Dish] {
        openDishes.filter { $0.home > 0 }.sorted {
            if $0.rank != $1.rank { return $0.rank < $1.rank }
            return $0.keepUntil < $1.keepUntil
        }
    }

    var cookedTotal: Int { book.dishes.reduce(0) { $0 + $1.cooked } }
    var homeTotal: Int { book.dishes.reduce(0) { $0 + $1.home } }
    var eatenTotal: Int { book.dishes.reduce(0) { $0 + $1.eaten } }
    var clearedTotal: Int { book.dishes.reduce(0) { $0 + $1.cleared } }
    var sentTotal: Int { book.handoffs.reduce(0) { $0 + $1.portions } }

    func saveDish(_ dish: Dish) {
        var dish = dish
        let isNew = !book.dishes.contains { $0.id == dish.id }
        if isNew {
            dish.rank = (book.dishes.map(\.rank).max() ?? -1) + 1
        }
        if dish.home > 0, dish.state != .open {
            dish.state = .open
            dish.closedOn = nil
        } else if dish.home == 0, dish.state == .open {
            dish.state = dish.eaten == 0 && dish.cleared == 0 && sent(from: dish.id) > 0 ? .gone : .eaten
            dish.closedOn = Date()
        }
        commit { book in
            if let index = book.dishes.firstIndex(where: { $0.id == dish.id }) {
                book.dishes[index] = dish
            } else {
                book.dishes.append(dish)
            }
        }
    }

    func deleteDish(_ id: UUID) {
        photos.delete(dish(id)?.photo)
        commit { book in
            book.dishes.removeAll { $0.id == id }
            book.handoffs.removeAll { $0.dishID == id }
            for index in book.tins.indices where book.tins[index].dishID == id {
                book.tins[index].dishID = nil
            }
            for index in book.plates.indices {
                book.plates[index].slots = book.plates[index].slots.map { $0 == id ? nil : $0 }
            }
            book.plates.removeAll { $0.slots.allSatisfy { $0 == nil } }
        }
    }

    func eatOne(_ id: UUID) {
        mutateDish(id) { dish in
            guard dish.home > 0 else { return }
            dish.home -= 1
            dish.eaten += 1
            if dish.home == 0 {
                dish.state = .eaten
                dish.closedOn = Date()
            }
        }
    }

    func close(_ id: UUID, as state: DishState) {
        mutateDish(id) { dish in
            if state == .cleared {
                dish.cleared += dish.home
            } else {
                dish.eaten += dish.home
            }
            dish.home = 0
            dish.state = state
            dish.closedOn = Date()
        }
    }

    func reopen(_ id: UUID) {
        guard let current = dish(id) else { return }
        let used = used(current)
        mutateDish(id) { dish in
            if dish.home == 0 {
                if dish.eaten > 0 {
                    dish.eaten -= 1
                } else if dish.cleared > 0 {
                    dish.cleared -= 1
                } else {
                    dish.cooked = max(dish.cooked, used + 1)
                }
                dish.home = 1
            }
            dish.state = .open
            dish.closedOn = nil
        }
    }

    func setFreshness(_ id: UUID, _ freshness: Freshness) {
        let today = Date().startOfDay
        mutateDish(id) { dish in
            dish.freshness = freshness
            switch freshness {
            case .good:
                break
            case .drying:
                dish.keepUntil = min(dish.keepUntil, today.adding(days: 1))
            case .today:
                dish.keepUntil = min(dish.keepUntil, today)
            }
        }
    }

    func raise(_ id: UUID) {
        var order = queue.map(\.id)
        guard let index = order.firstIndex(of: id), index > 0 else { return }
        order.swapAt(index, index - 1)
        commit { book in
            for (rank, dishID) in order.enumerated() {
                if let position = book.dishes.firstIndex(where: { $0.id == dishID }) {
                    book.dishes[position].rank = rank
                }
            }
        }
    }

    @discardableResult
    func hand(dishID: UUID, guestID: UUID, portions: Int, date: Date, withTin: Bool, returnBy: Date?) -> Bool {
        guard let dish = dish(dishID), let guest = guest(guestID), portions > 0, dish.home >= portions else { return false }
        commit { book in
            guard let index = book.dishes.firstIndex(where: { $0.id == dishID }) else { return }
            book.dishes[index].home -= portions
            if book.dishes[index].home == 0 {
                book.dishes[index].state = .gone
                book.dishes[index].closedOn = Date()
            }
            book.handoffs.append(Handoff(dishID: dishID, guestID: guestID, portions: portions, date: date))
            if withTin {
                book.tins.append(Tin(label: "\(dish.name) for \(guest.name)", dishID: dishID, holderID: guestID, returnBy: returnBy))
            }
        }
        return true
    }

    @discardableResult
    func changeHandoff(_ id: UUID, by delta: Int) -> Bool {
        guard let handoff = book.handoffs.first(where: { $0.id == id }), let dish = dish(handoff.dishID) else { return false }
        if delta > 0, dish.home < delta { return false }
        let portions = handoff.portions + delta
        guard portions >= 0 else { return false }
        if portions == 0 {
            removeHandoff(id)
            return true
        }
        commit { book in
            guard let h = book.handoffs.firstIndex(where: { $0.id == id }),
                  let d = book.dishes.firstIndex(where: { $0.id == handoff.dishID }) else { return }
            book.handoffs[h].portions = portions
            book.dishes[d].home -= delta
            Self.settle(&book.dishes[d])
        }
        return true
    }

    func removeHandoff(_ id: UUID) {
        guard let handoff = book.handoffs.first(where: { $0.id == id }) else { return }
        commit { book in
            book.handoffs.removeAll { $0.id == id }
            guard let d = book.dishes.firstIndex(where: { $0.id == handoff.dishID }) else { return }
            book.dishes[d].home += handoff.portions
            Self.settle(&book.dishes[d])
        }
    }

    func saveGuest(_ guest: Guest) {
        commit { book in
            if let index = book.guests.firstIndex(where: { $0.id == guest.id }) {
                book.guests[index] = guest
            } else {
                book.guests.append(guest)
            }
        }
    }

    func deleteGuest(_ id: UUID) {
        commit { book in
            book.guests.removeAll { $0.id == id }
            for handoff in book.handoffs where handoff.guestID == id {
                guard let d = book.dishes.firstIndex(where: { $0.id == handoff.dishID }) else { continue }
                book.dishes[d].home += handoff.portions
                Self.settle(&book.dishes[d])
            }
            book.handoffs.removeAll { $0.guestID == id }
            for index in book.tins.indices where book.tins[index].holderID == id {
                book.tins[index].holderID = nil
            }
        }
    }

    func saveTin(_ tin: Tin) {
        commit { book in
            if let index = book.tins.firstIndex(where: { $0.id == tin.id }) {
                book.tins[index] = tin
            } else {
                book.tins.append(tin)
            }
        }
    }

    func deleteTin(_ id: UUID) {
        photos.delete(tin(id)?.photo)
        commit { book in
            book.tins.removeAll { $0.id == id }
        }
    }

    func markTin(_ id: UUID, back: Bool) {
        commit { book in
            guard let index = book.tins.firstIndex(where: { $0.id == id }) else { return }
            book.tins[index].cameBack = back ? Date() : nil
        }
    }

    func savePlate(_ plate: TomorrowPlate) {
        commit { book in
            if let index = book.plates.firstIndex(where: { $0.id == plate.id }) {
                book.plates[index] = plate
            } else {
                book.plates.append(plate)
            }
        }
    }

    func deletePlate(_ id: UUID) {
        commit { book in
            book.plates.removeAll { $0.id == id }
        }
    }

    func updateNight(_ night: Night) {
        commit { book in
            book.night = night
        }
    }

    func removeSample() {
        let dishIDs = Set(book.dishes.filter(\.isSample).map(\.id))
        let guestIDs = Set(book.guests.filter(\.isSample).map(\.id))
        for dish in book.dishes where dish.isSample {
            photos.delete(dish.photo)
        }
        for tin in book.tins where tin.isSample {
            photos.delete(tin.photo)
        }
        commit { book in
            book.dishes.removeAll { $0.isSample }
            book.guests.removeAll { $0.isSample }
            book.handoffs.removeAll { $0.isSample || dishIDs.contains($0.dishID) || guestIDs.contains($0.guestID) }
            book.tins.removeAll { $0.isSample }
            for index in book.tins.indices {
                if let dishID = book.tins[index].dishID, dishIDs.contains(dishID) {
                    book.tins[index].dishID = nil
                }
                if let holder = book.tins[index].holderID, guestIDs.contains(holder) {
                    book.tins[index].holderID = nil
                }
            }
            for index in book.plates.indices {
                book.plates[index].slots = book.plates[index].slots.map { slot in
                    slot.flatMap { dishIDs.contains($0) ? nil : $0 }
                }
            }
            book.plates.removeAll { $0.isSample || $0.slots.allSatisfy { $0 == nil } }
        }
    }

    func clearEverything() {
        for dish in book.dishes {
            photos.delete(dish.photo)
        }
        for tin in book.tins {
            photos.delete(tin.photo)
        }
        commit { book in
            book.dishes = []
            book.guests = []
            book.handoffs = []
            book.tins = []
            book.plates = []
            book.night.isClosed = false
        }
    }

    func refreshReminders() {
        let settings = AppSettings.shared
        ReminderScheduler.shared.refresh(dishes: book.dishes, tins: book.tins, enabled: settings.reminderOn, hour: settings.reminderHour)
    }

    private func mutateDish(_ id: UUID, _ change: (inout Dish) -> Void) {
        commit { book in
            guard let index = book.dishes.firstIndex(where: { $0.id == id }) else { return }
            change(&book.dishes[index])
        }
    }

    private static func settle(_ dish: inout Dish) {
        if dish.home > 0, dish.state != .open {
            dish.state = .open
            dish.closedOn = nil
        } else if dish.home == 0, dish.state == .open {
            dish.state = .gone
            dish.closedOn = Date()
        }
    }

    private func commit(_ change: (inout LeftoverBook) -> Void) {
        var copy = book
        change(&copy)
        book = copy
        save()
        refreshReminders()
    }

    private func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(book) else { return }
        try? data.write(to: bookSpot, options: .atomic)
    }
}
