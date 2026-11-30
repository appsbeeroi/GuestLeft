import SwiftUI
import Observation

@Observable
final class DishEditorViewModel {
    var name: String
    var course: Course
    var place: Place
    var cooked: Int {
        didSet {
            if home > cooked - used {
                home = max(0, cooked - used)
            }
        }
    }
    var home: Int
    var keepUntil: Date
    var note: String
    var photo: PhotoPick
    var notice: Notice?
    var didFinish = false

    @ObservationIgnored private let original: Dish?
    @ObservationIgnored private let used: Int
    @ObservationIgnored private let store = LeftoverStore.shared

    init(dishID: UUID?) {
        let store = LeftoverStore.shared
        let dish = store.dish(dishID)
        original = dish
        used = dish.map { store.used($0) } ?? 0
        name = dish?.name ?? ""
        course = dish?.course ?? .main
        place = dish?.place ?? .fridge
        cooked = dish?.cooked ?? 6
        home = dish?.home ?? 6
        keepUntil = dish?.keepUntil ?? Date().startOfDay.adding(days: 3)
        note = dish?.note ?? ""
        photo = PhotoPick(name: dish?.photo)
    }

    var title: String {
        original == nil ? "Put a dish down" : "Edit dish"
    }

    var saveTitle: String {
        original == nil ? "Put it on the table" : "Save changes"
    }

    var isCookedLocked: Bool {
        original != nil && store.night.isClosed
    }

    var cookedRange: ClosedRange<Int> {
        isCookedLocked ? cooked...cooked : max(1, home + used)...99
    }

    var homeRange: ClosedRange<Int> {
        (original == nil ? 1 : 0)...max(original == nil ? 1 : 0, cooked - used)
    }

    var cookedCaption: String {
        if isCookedLocked { return "The night is closed, this number is fixed" }
        return used > 0 ? "\(used) already eaten, cleared or sent" : "Everything that came to the table"
    }

    var homeCaption: String {
        "Portions still in your kitchen"
    }

    var stripStart: Date {
        min(Date().startOfDay, keepUntil.startOfDay).adding(days: -3)
    }

    func pickCourse(_ value: Course) {
        SoundPlayer.shared.play(.tap)
        course = value
    }

    func pickPlace(_ value: Place) {
        SoundPlayer.shared.play(.tap)
        place = value
    }

    func camera() {
        if !photo.openCamera() {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artPlate, title: "No camera here", message: "This device has no camera. Pick a photo from the library instead.")
        }
    }

    func limitReached() {
        SoundPlayer.shared.play(.nudge)
        notice = Notice(art: .sealDrying, title: "That is the limit", message: isCookedLocked ? "The night is closed, so the cooked count stays as it is." : "Portions at home cannot be more than what was cooked minus what already left.")
    }

    func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artPlate, title: "Name the dish", message: "A plate without a name is hard to find tomorrow.")
            return
        }
        var dish = original ?? Dish(name: trimmed, course: course, place: place, cooked: cooked, home: home, keepUntil: keepUntil)
        dish.name = trimmed
        dish.course = course
        dish.place = place
        dish.cooked = cooked
        dish.home = home
        dish.keepUntil = keepUntil.startOfDay
        dish.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        dish.photo = photo.commit(replacing: original?.photo)
        if original != nil, keepUntil.startOfDay > Date().startOfDay.adding(days: 1), dish.freshness == .today {
            dish.freshness = .good
        }
        store.saveDish(dish)
        SoundPlayer.shared.play(.save)
        didFinish = true
    }
}
