import SwiftUI
import Observation

@Observable
final class TinsViewModel {
    var editor: EditorRoute?
    var notice: Notice?

    @ObservationIgnored private let store = LeftoverStore.shared

    var out: [Tin] {
        store.tins.filter { !$0.isBack }.sorted { ($0.returnBy ?? .distantFuture) < ($1.returnBy ?? .distantFuture) }
    }

    var back: [Tin] {
        store.tins.filter(\.isBack).sorted { ($0.cameBack ?? .distantPast) > ($1.cameBack ?? .distantPast) }
    }

    var overdue: Int {
        out.filter(\.isOverdue).count
    }

    var subtitle: String {
        guard !store.tins.isEmpty else { return "No tins have left yet" }
        return overdue > 0 ? "\(out.count) out, \(overdue) overdue" : "\(out.count) out, \(back.count) back home"
    }

    var isEmpty: Bool {
        store.tins.isEmpty
    }

    func holder(of tin: Tin) -> String {
        store.guest(tin.holderID)?.name ?? "With us"
    }

    func ornament(of tin: Tin) -> ImageResource? {
        store.guest(tin.holderID)?.ornament.art
    }

    func photo(of tin: Tin) -> UIImage? {
        PhotoStore.shared.image(named: tin.photo)
    }

    func status(of tin: Tin) -> String {
        if let back = tin.cameBack { return "Home \(back.relativeDay.lowercased())" }
        if let due = tin.returnBy { return tin.isOverdue ? "Overdue since \(due.shortDay)" : "Back by \(due.shortDay)" }
        return "No return date"
    }

    func statusTint(of tin: Tin) -> Color {
        if tin.isBack { return .spruce }
        return tin.isOverdue ? .berry : .creamDim
    }

    func add() {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: nil)
    }

    func open(_ tin: Tin) {
        SoundPlayer.shared.play(.tap)
        editor = EditorRoute(itemID: tin.id)
    }

    func cameBack(_ tin: Tin) {
        withAnimation(.bouncy) {
            store.markTin(tin.id, back: true)
        }
        SoundPlayer.shared.play(.tinHome)
        notice = Notice(art: .sealHome, title: "The tin is home", message: "\(tin.label) is back on your shelf.")
    }
}
