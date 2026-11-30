import SwiftUI
import Observation

@Observable
final class TinEditorViewModel {
    var label: String
    var note: String
    var dishID: UUID?
    var holderID: UUID?
    var hasReturn: Bool
    var returnBy: Date
    var photo: PhotoPick
    var notice: Notice?
    var didFinish = false

    @ObservationIgnored private let original: Tin?
    @ObservationIgnored private let store = LeftoverStore.shared

    init(tinID: UUID?) {
        let tin = LeftoverStore.shared.tin(tinID)
        original = tin
        label = tin?.label ?? ""
        note = tin?.note ?? ""
        dishID = tin?.dishID
        holderID = tin?.holderID
        hasReturn = tin.map { $0.returnBy != nil } ?? true
        returnBy = tin?.returnBy ?? Date().startOfDay.adding(days: 7)
        photo = PhotoPick(name: tin?.photo)
    }

    var title: String {
        original == nil ? "New tin" : "Tin"
    }

    var isExisting: Bool {
        original != nil
    }

    var isBack: Bool {
        store.tin(original?.id)?.isBack ?? false
    }

    var stripStart: Date {
        min(returnBy, Date()).startOfDay.adding(days: -7)
    }

    var guests: [Guest] {
        store.guests.sorted { $0.createdAt < $1.createdAt }
    }

    var dishes: [Dish] {
        store.dishes.sorted { $0.createdAt > $1.createdAt }
    }

    var preview: String {
        let text = label.trimmingCharacters(in: .whitespaces)
        return text.isEmpty ? "Your label" : text
    }

    func pickHolder(_ id: UUID?) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) { holderID = id }
    }

    func pickDish(_ id: UUID?) {
        SoundPlayer.shared.play(.tap)
        withAnimation(.soft) {
            dishID = id
            if label.trimmingCharacters(in: .whitespaces).isEmpty, let name = store.dish(id)?.name {
                label = name
            }
        }
    }

    func camera() {
        if !photo.openCamera() {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artTin, title: "No camera here", message: "This device has no camera. Pick a lid photo from the library instead.")
        }
    }

    func cameBack() {
        guard let original else { return }
        store.markTin(original.id, back: true)
        SoundPlayer.shared.play(.tinHome)
        notice = Notice(art: .sealHome, title: "The tin is home", message: "\(original.label) is back on your shelf.") { [weak self] in
            self?.didFinish = true
        }
    }

    func sendOut() {
        guard let original else { return }
        withAnimation(.soft) {
            store.markTin(original.id, back: false)
        }
        SoundPlayer.shared.play(.sent)
    }

    func save() {
        let text = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artTin, title: "Write on the label", message: "A short label helps you tell your tins apart.")
            return
        }
        var tin = store.tin(original?.id) ?? Tin(label: text)
        tin.label = text
        tin.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        tin.dishID = dishID
        tin.holderID = holderID
        tin.returnBy = hasReturn ? returnBy.startOfDay : nil
        tin.photo = photo.commit(replacing: original?.photo)
        store.saveTin(tin)
        SoundPlayer.shared.play(.save)
        didFinish = true
    }

    func delete() {
        guard let original else { return }
        notice = Notice(art: .artTin, title: "Remove this tin?", message: "\(original.label) disappears from both shelves.", confirm: "Remove tin", kind: .danger, cancel: "Keep it") { [weak self] in
            self?.store.deleteTin(original.id)
            SoundPlayer.shared.play(.delete)
            self?.didFinish = true
        }
    }
}
