import SwiftUI
import Observation

@Observable
final class SideboardViewModel {
    enum Drawer: String, CaseIterable, Identifiable {
        case night
        case sounds
        case reminder
        case privacy
        case shelf

        var id: String { rawValue }

        var title: String {
            switch self {
            case .night: "The night"
            case .sounds: "Sounds"
            case .reminder: "Morning reminder"
            case .privacy: "Privacy"
            case .shelf: "Clean the shelf"
            }
        }

        var icon: ImageResource {
            switch self {
            case .night: .markSparkle
            case .sounds: .markSound
            case .reminder: .markBell
            case .privacy: .markShield
            case .shelf: .markTrash
            }
        }

        var tint: Color {
            switch self {
            case .night: .gold
            case .sounds: .candy
            case .reminder: .frost
            case .privacy: .spruce
            case .shelf: .berry
            }
        }
    }

    var open: Drawer? = .night
    var title: String
    var host: String
    var date: Date
    var seats: Int
    var showPrivacy = false
    var notice: Notice?

    @ObservationIgnored private let store = LeftoverStore.shared
    @ObservationIgnored let settings = AppSettings.shared

    init() {
        let night = LeftoverStore.shared.night
        title = night.title
        host = night.host
        date = night.date
        seats = night.seats
    }

    var isClosed: Bool {
        store.night.isClosed
    }

    var hasSample: Bool {
        store.hasSample
    }

    var subtitle: String {
        let name = store.night.host.trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? "Everything in its drawer" : "Hosted by \(name)"
    }

    var stats: [(art: ImageResource, value: Int, title: String)] {
        [
            (.artOrnamentCandy, store.cookedTotal, "Cooked"),
            (.artOrnamentGrape, store.sentTotal, "Handed"),
            (.artOrnamentGold, store.eatenTotal, "Eaten"),
            (.artOrnamentFrost, store.homeTotal, "Still home")
        ]
    }

    var seasonGoal: Int {
        max(1, PlatterTuning.seasonPlatesGoal)
    }

    var seasonValue: Int {
        store.sentTotal
    }

    var seasonProgress: Double {
        min(Double(seasonValue) / Double(seasonGoal), 1)
    }

    var seasonLine: String {
        if seasonValue >= seasonGoal {
            return "Season goal reached — the table kept giving."
        }
        return "\(seasonValue) of \(seasonGoal) portions shared this season"
    }

    var recentShares: [String] {
        let depth = max(1, PlatterTuning.stripPreviewDepth)
        return store.handoffs
            .sorted { $0.date > $1.date }
            .prefix(depth)
            .map { store.guest($0.guestID)?.name ?? "Guest" }
    }

    var footerNote: String {
        PlatterTuning.sideboardFooter
    }

    var versionText: String {
        let number = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.1"
        return "GuestLeft \(number)"
    }

    var isDirty: Bool {
        let night = store.night
        return night.title != title.trimmingCharacters(in: .whitespaces) || night.host != host.trimmingCharacters(in: .whitespaces) || !Calendar.current.isDate(night.date, inSameDayAs: date) || night.seats != seats
    }

    var soundsOn: Bool {
        get { settings.soundsOn }
        set {
            settings.soundsOn = newValue
            SoundPlayer.shared.play(.toggle, force: true)
        }
    }

    var reminderOn: Bool {
        get { settings.reminderOn }
        set { setReminder(newValue) }
    }

    var stripStart: Date {
        min(date, Date()).startOfDay.adding(days: -30)
    }

    var hours: [Int] {
        [7, 8, 9, 10, 12, 18, 20]
    }

    func hourTitle(_ hour: Int) -> String {
        var parts = DateComponents()
        parts.hour = hour
        let date = Calendar.current.date(from: parts) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }

    func toggle(_ drawer: Drawer) {
        SoundPlayer.shared.play(.page)
        withAnimation(.bouncy) {
            open = open == drawer ? nil : drawer
        }
    }

    func saveNight() {
        let name = title.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else {
            SoundPlayer.shared.play(.nudge)
            notice = Notice(art: .artCandle, title: "Name the night", message: "Give the evening a short name, like New Year's Eve.")
            return
        }
        var night = store.night
        night.title = name
        night.host = host.trimmingCharacters(in: .whitespaces)
        night.date = date.startOfDay
        night.seats = seats
        store.updateNight(night)
        SoundPlayer.shared.play(.save)
    }

    func toggleClosed() {
        if isClosed {
            var night = store.night
            night.isClosed = false
            store.updateNight(night)
            SoundPlayer.shared.play(.toggle)
            return
        }
        notice = Notice(art: .artCloche, title: "Close the night?", message: "Portions can no longer be added to dishes. You can still eat, hand over and clear what is left.", confirm: "Close it", kind: .gold, cancel: "Not yet") { [weak self] in
            guard let self else { return }
            var night = self.store.night
            night.isClosed = true
            self.store.updateNight(night)
            SoundPlayer.shared.play(.cleared)
        }
    }

    func isOn(_ sound: Sound) -> Bool {
        !settings.mutedSounds.contains(sound.rawValue)
    }

    func toggleSound(_ sound: Sound) {
        let enabled = !isOn(sound)
        withAnimation(.soft) {
            settings.setSound(sound, enabled: enabled)
        }
        if enabled {
            SoundPlayer.shared.play(sound, force: true)
        }
    }

    func listen(_ sound: Sound) {
        SoundPlayer.shared.play(sound, force: true)
    }

    func setReminder(_ on: Bool) {
        guard on else {
            settings.reminderOn = false
            store.refreshReminders()
            SoundPlayer.shared.play(.toggle)
            return
        }
        Task {
            let granted = await ReminderScheduler.shared.requestAccess()
            if granted {
                settings.reminderOn = true
                store.refreshReminders()
                SoundPlayer.shared.play(.toggle)
            } else {
                settings.reminderOn = false
                SoundPlayer.shared.play(.nudge)
                notice = Notice(art: .artCandle, title: "Notifications are off", message: "Allow notifications for GuestLeft in Settings to get a nudge before food runs out.")
            }
        }
    }

    func setHour(_ hour: Int) {
        SoundPlayer.shared.play(.tap)
        settings.reminderHour = hour
        store.refreshReminders()
    }

    func openPrivacy() {
        SoundPlayer.shared.play(.tap)
        showPrivacy = true
    }

    func removeSample() {
        notice = Notice(art: .artEmptyTable, title: "Remove the example?", message: "Example dishes, guests and tins leave the app. Everything you added yourself stays.", confirm: "Remove example", kind: .danger, cancel: "Keep it") { [weak self] in
            self?.store.removeSample()
            SoundPlayer.shared.play(.delete)
        }
    }

    func clearEverything() {
        notice = Notice(art: .artEmptyTable, title: "Clear everything?", message: "Every dish, guest, tin and planned plate is deleted. This cannot be undone.", confirm: "Clear all", kind: .danger, cancel: "Cancel") { [weak self] in
            self?.store.clearEverything()
            SoundPlayer.shared.play(.cleared)
        }
    }
}
