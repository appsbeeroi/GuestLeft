import SwiftUI
import Observation

@Observable
final class GuestDetailViewModel {
    struct Line: Identifiable {
        let id: UUID
        let dish: String
        let photo: UIImage?
        let portions: Int
        let date: Date
    }

    let guestID: UUID
    var editor: EditorRoute?
    var handing: HandRoute?
    var tinEditor: EditorRoute?
    var notice: Notice?
    var shouldClose = false
    var swing = false

    @ObservationIgnored private let store = LeftoverStore.shared

    init(guestID: UUID) {
        self.guestID = guestID
    }

    var guest: Guest? {
        store.guest(guestID)
    }

    var lines: [Line] {
        store.handoffs(forGuest: guestID).map { handoff in
            let dish = store.dish(handoff.dishID)
            return Line(id: handoff.id, dish: dish?.name ?? "Dish", photo: PhotoStore.shared.image(named: dish?.photo), portions: handoff.portions, date: handoff.date)
        }
    }

    var tins: [Tin] {
        store.tins(forGuest: guestID).sorted { !$0.isBack && $1.isBack }
    }

    var portions: Int {
        lines.reduce(0) { $0 + $1.portions }
    }

    var dishCount: Int {
        Set(store.handoffs(forGuest: guestID).map(\.dishID)).count
    }

    var tinsOut: Int {
        tins.filter { !$0.isBack }.count
    }

    func tinStatus(_ tin: Tin) -> String {
        if let back = tin.cameBack { return "Came back \(back.relativeDay.lowercased())" }
        if let due = tin.returnBy { return tin.isOverdue ? "Overdue since \(due.shortDay)" : "Back by \(due.shortDay)" }
        return "No return date"
    }

    func startSwing() {
        withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
            swing = true
        }
    }

    func hand() {
        guard !store.queue.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artEmptyTable, title: "Nothing to hand over", message: "Every dish has left the kitchen already. Put a new dish on the table first.")
            return
        }
        SoundPlayer.shared.play(.tap)
        handing = HandRoute(mode: .toGuest(guestID))
    }

    func edit() {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: guestID)
    }

    func openTin(_ tin: Tin) {
        SoundPlayer.shared.play(.tap)
        tinEditor = EditorRoute(itemID: tin.id)
    }

    func change(_ line: Line, by delta: Int) {
        if store.changeHandoff(line.id, by: delta) {
            SoundPlayer.shared.play(delta > 0 ? .sent : .tap)
        } else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .sealDrying, title: "Not enough left", message: "There are no more portions of \(line.dish) at home.")
        }
    }

    func remove(_ line: Line) {
        notice = Notice(art: .sealSent, title: "Take it back?", message: "\(line.portions) \(line.portions == 1 ? "portion" : "portions") of \(line.dish) will return to your kitchen count.", confirm: "Take it back", cancel: "Leave it") { [weak self] in
            self?.store.removeHandoff(line.id)
            SoundPlayer.shared.play(.delete)
        }
    }

    func tinCameBack(_ tin: Tin) {
        withAnimation(.soft) {
            store.markTin(tin.id, back: true)
        }
        SoundPlayer.shared.play(.tinHome)
        notice = Notice(art: .sealHome, title: "The tin is home", message: "\(tin.label) is back on your shelf.")
    }

    func delete() {
        guard let guest else { return }
        notice = Notice(art: guest.ornament.art, title: "Remove \(guest.name)?", message: "Their handoffs are removed. Tins they hold move back to you.", confirm: "Remove guest", kind: .danger, cancel: "Keep") { [weak self] in
            guard let self else { return }
            self.store.deleteGuest(self.guestID)
            SoundPlayer.shared.play(.delete)
            self.shouldClose = true
        }
    }
}
