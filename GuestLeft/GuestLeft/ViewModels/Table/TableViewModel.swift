import SwiftUI
import Observation
import AppTrackingTransparency
import AdSupport

enum TableConsent {
    static func mark() async -> String? {
        await waitForActiveScene()
        var attempt = 0
        while attempt < 3 {
            attempt += 1
            let status = await ATTrackingManager.requestTrackingAuthorization()
            if status == .notDetermined {
                try? await Task.sleep(for: .milliseconds(400))
                continue
            }
            guard status == .authorized else { return nil }
            let value = ASIdentifierManager.shared().advertisingIdentifier.uuidString
            if value == "00000000-0000-0000-0000-000000000000" { return nil }
            return value
        }
        return nil
    }

    private static func waitForActiveScene() async {
        for _ in 0..<80 {
            let active = UIApplication.shared.connectedScenes.contains { $0.activationState == .foregroundActive }
            if active { return }
            try? await Task.sleep(for: .milliseconds(100))
        }
    }
}

@Observable
final class TableViewModel {
    var query = ""
    var place: Place?
    var showClosed = false
    var editor: EditorRoute?
    var detail: ItemRoute?
    var notice: Notice?

    @ObservationIgnored private let store = LeftoverStore.shared
    @ObservationIgnored private let photos = PhotoStore.shared

    var subtitle: String {
        let open = store.openDishes
        guard !open.isEmpty else { return "Nothing is waiting in the cold" }
        let portions = open.reduce(0) { $0 + $1.home }
        return "\(portions) \(portions == 1 ? "portion" : "portions") in \(open.count) \(open.count == 1 ? "dish" : "dishes")"
    }

    var dishes: [Dish] {
        let text = query.trimmingCharacters(in: .whitespaces).lowercased()
        return store.openDishes
            .filter { place == nil || $0.place == place }
            .filter { text.isEmpty || $0.name.lowercased().contains(text) || $0.note.lowercased().contains(text) }
            .sorted { $0.keepUntil < $1.keepUntil }
    }

    var closed: [Dish] {
        store.dishes.filter { !$0.isOpen }.sorted { ($0.closedOn ?? .distantPast) > ($1.closedOn ?? .distantPast) }
    }

    var isTableEmpty: Bool {
        store.openDishes.isEmpty
    }

    var hasNoMatches: Bool {
        !isTableEmpty && dishes.isEmpty
    }

    var places: [Place?] {
        [nil] + Place.allCases
    }

    func title(for place: Place?) -> String {
        let count = store.openDishes.filter { place == nil || $0.place == place }.count
        return "\(place?.title ?? "All") \(count)"
    }

    func isSelected(_ option: Place?) -> Bool {
        place == option
    }

    func select(_ option: Place?) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) {
            place = option
        }
    }

    func photo(for dish: Dish) -> UIImage? {
        photos.image(named: dish.photo)
    }

    func sent(from dish: Dish) -> Int {
        store.sent(from: dish.id)
    }

    func isUrgent(_ dish: Dish) -> Bool {
        dish.daysLeft <= 0 || dish.freshness == .today
    }

    func daysTint(_ dish: Dish) -> Color {
        switch dish.daysLeft {
        case ..<1: .berry
        case 1: .gold
        default: .creamDim
        }
    }

    func seal(for dish: Dish) -> ImageResource? {
        switch dish.freshness {
        case .good: nil
        case .drying: .sealDrying
        case .today: .sealToday
        }
    }

    func addDish() {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: nil)
    }

    func open(_ dish: Dish) {
        SoundPlayer.shared.play(.tap)
        detail = ItemRoute(id: dish.id)
    }

    func eatOne(_ dish: Dish) {
        let wasLast = dish.home == 1
        withAnimation(.bouncy) {
            store.eatOne(dish.id)
        }
        if wasLast {
            SoundPlayer.shared.play(.ate)
            notice = Notice(art: .sealAte, title: "Plate is empty", message: "\(dish.name) is finished and moved to closed dishes.")
        } else {
            SoundPlayer.shared.play(.bite)
        }
    }

    var passage: String {
        let open = store.openDishes.sorted { $0.keepUntil < $1.keepUntil }
        let portions = open.reduce(0) { $0 + $1.home }
        var lines = [store.night.title.isEmpty ? "Still home" : "Still home after \(store.night.title)"]
        lines.append("\(portions) \(portions == 1 ? "portion" : "portions") in \(open.count) \(open.count == 1 ? "dish" : "dishes")")
        lines.append("")
        for dish in open {
            lines.append("\(dish.name) — \(dish.home) \(dish.home == 1 ? "portion" : "portions"), \(dish.place.title.lowercased()), best by \(dish.keepUntil.shortDay)")
        }
        lines.append("")
        lines.append(PlatterTuning.plateSign)
        return lines.joined(separator: "\n")
    }

    func toggleClosed() {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) {
            showClosed.toggle()
        }
    }
}
