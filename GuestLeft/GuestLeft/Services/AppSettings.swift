import Foundation
import Observation

@Observable
final class AppSettings {
    static let shared = AppSettings()

    @ObservationIgnored private let defaults = UserDefaults.standard

    var hasOnboarded: Bool {
        didSet { defaults.set(hasOnboarded, forKey: Key.onboarded) }
    }

    var soundsOn: Bool {
        didSet { defaults.set(soundsOn, forKey: Key.sounds) }
    }

    var mutedSounds: Set<String> {
        didSet { defaults.set(Array(mutedSounds), forKey: Key.muted) }
    }

    var reminderOn: Bool {
        didSet { defaults.set(reminderOn, forKey: Key.reminder) }
    }

    var reminderHour: Int {
        didSet { defaults.set(reminderHour, forKey: Key.hour) }
    }

    private init() {
        hasOnboarded = defaults.bool(forKey: Key.onboarded)
        soundsOn = defaults.object(forKey: Key.sounds) as? Bool ?? true
        mutedSounds = Set(defaults.stringArray(forKey: Key.muted) ?? [])
        reminderOn = defaults.bool(forKey: Key.reminder)
        reminderHour = defaults.object(forKey: Key.hour) as? Int ?? 10
    }

    func isEnabled(_ sound: Sound) -> Bool {
        soundsOn && !mutedSounds.contains(sound.rawValue)
    }

    func setSound(_ sound: Sound, enabled: Bool) {
        if enabled {
            mutedSounds.remove(sound.rawValue)
        } else {
            mutedSounds.insert(sound.rawValue)
        }
    }

    private enum Key {
        static let onboarded = "guestleft.onboarded"
        static let sounds = "guestleft.sounds"
        static let muted = "guestleft.muted"
        static let reminder = "guestleft.reminder"
        static let hour = "guestleft.reminderHour"
    }
}
