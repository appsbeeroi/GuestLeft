import SwiftUI
import Observation

@Observable
final class OnboardingViewModel {
    struct Page: Identifiable {
        let id: Int
        let kicker: String
        let title: String
        let message: String
    }

    let pages = [
        Page(id: 0, kicker: "Card one", title: "Food leaves in tins", message: "After the night half the table rides home with guests. GuestLeft keeps what stayed, what left and how long it keeps."),
        Page(id: 1, kicker: "Card two", title: "Who took a share", message: "Hand portions to guests, close dishes as eaten or cleared and welcome every tin back on the shelf."),
        Page(id: 2, kicker: "Your card", title: "Set the table", message: "Tell us who is hosting and when the night was.")
    ]

    var index = 0
    var drag: CGFloat = 0
    var host = ""
    var nightDate: Date
    var seats: Int
    var notice: Notice?

    @ObservationIgnored private let onFinish: () -> Void
    @ObservationIgnored private let store = LeftoverStore.shared
    @ObservationIgnored private let settings = AppSettings.shared

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
        nightDate = LeftoverStore.shared.night.date
        seats = LeftoverStore.shared.night.seats
        host = LeftoverStore.shared.night.host
    }

    var isLast: Bool {
        index == pages.count - 1
    }

    var primaryTitle: String {
        isLast ? "Set the table" : "Next"
    }

    var stripStart: Date {
        nightDate.startOfDay.adding(days: -12)
    }

    func isLit(_ candle: Int) -> Bool {
        candle <= index
    }

    func offset(for page: Int) -> CGFloat {
        let distance = page - index
        if distance < 0 { return -520 }
        if distance == 0 { return drag }
        return 0
    }

    func lift(for page: Int) -> CGFloat {
        let distance = page - index
        return distance > 0 ? CGFloat(distance) * 18 : 0
    }

    func scale(for page: Int) -> CGFloat {
        let distance = page - index
        return distance > 0 ? 1 - CGFloat(distance) * 0.06 : 1
    }

    func tilt(for page: Int) -> Double {
        let distance = page - index
        if distance < 0 { return -14 }
        if distance == 0 { return Double(drag / 22) }
        return Double(distance) * (distance.isMultiple(of: 2) ? -2.5 : 2.5)
    }

    func layer(for page: Int) -> Double {
        Double(pages.count - abs(page - index))
    }

    func primary() {
        if isLast {
            complete()
        } else {
            go(to: index + 1)
        }
    }

    func back() {
        go(to: index - 1)
    }

    func dragChanged(_ value: CGFloat) {
        let resisted = (value > 0 && index == 0) || (value < 0 && isLast) ? value / 4 : value
        drag = resisted
    }

    func dragEnded(_ value: CGFloat) {
        if value < -90, !isLast {
            go(to: index + 1)
        } else if value > 90, index > 0 {
            go(to: index - 1)
        }
        withAnimation(.bouncy) {
            drag = 0
        }
    }

    private func go(to page: Int) {
        guard pages.indices.contains(page) else { return }
        SoundPlayer.shared.play(.page)
        withAnimation(.bouncy) {
            index = page
            drag = 0
        }
    }

    private func complete() {
        let name = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artCandle, title: "Who is hosting?", message: "Add your name so the place cards know whose table this is.")
            return
        }
        var night = store.night
        night.host = name
        night.date = nightDate
        night.seats = seats
        store.updateNight(night)
        settings.hasOnboarded = true
        SoundPlayer.shared.play(.save)
        onFinish()
    }
}
