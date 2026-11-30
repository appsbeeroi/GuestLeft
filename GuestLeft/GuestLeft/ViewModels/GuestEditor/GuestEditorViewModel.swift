import SwiftUI
import Observation

@Observable
final class GuestEditorViewModel {
    var name: String
    var note: String
    var ornament: Ornament
    var notice: Notice?
    var didFinish = false

    @ObservationIgnored private let original: Guest?
    @ObservationIgnored private let store = LeftoverStore.shared

    init(guestID: UUID?) {
        let store = LeftoverStore.shared
        let guest = store.guest(guestID)
        original = guest
        name = guest?.name ?? ""
        note = guest?.note ?? ""
        ornament = guest?.ornament ?? Ornament.allCases[store.guests.count % Ornament.allCases.count]
    }

    var title: String {
        original == nil ? "New guest" : "Edit guest"
    }

    var initial: String {
        name.trimmingCharacters(in: .whitespaces).first.map { String($0).uppercased() } ?? "?"
    }

    func pick(_ value: Ornament) {
        SoundPlayer.shared.play(.tab)
        withAnimation(.bouncy) {
            ornament = value
        }
    }

    func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: ornament.art, title: "Who is it?", message: "Give the guest a name so their place card is not blank.")
            return
        }
        var guest = original ?? Guest(name: trimmed, ornament: ornament)
        guest.name = trimmed
        guest.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guest.ornament = ornament
        store.saveGuest(guest)
        SoundPlayer.shared.play(.save)
        didFinish = true
    }
}
