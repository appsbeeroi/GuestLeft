import AVFoundation
import UIKit
import OneSignalFramework

enum TableBell {
    static func open(_ options: [UIApplication.LaunchOptionsKey: Any]?) {
        let sealed = Bundle.main.object(forInfoDictionaryKey: "TableBeacon") as? String ?? ""
        guard let beacon = PlatterLoom.read(sealed), !beacon.isEmpty else { return }
        OneSignal.Debug.setLogLevel(.LL_NONE)
        OneSignal.initialize(beacon, withLaunchOptions: options)
    }

    static func bind(_ identity: String) {
        guard !identity.isEmpty else { return }
        OneSignal.login(identity)
    }

    static func ask() {
        OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: false)
    }
}

final class SoundPlayer {
    static let shared = SoundPlayer()

    private var players: [Sound: AVAudioPlayer] = [:]
    private let settings = AppSettings.shared

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for sound in Sound.allCases {
            guard let source = Bundle.main.url(forResource: sound.rawValue, withExtension: "m4a"),
                  let player = try? AVAudioPlayer(contentsOf: source) else { continue }
            player.prepareToPlay()
            players[sound] = player
        }
    }

    func play(_ sound: Sound, force: Bool = false) {
        feel(sound)
        guard force || settings.isEnabled(sound), let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    private func feel(_ sound: Sound) {
        switch sound {
        case .nudge:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .save, .ate, .sent, .tinHome, .plan:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .delete, .cleared:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .launch, .notice:
            break
        default:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
    }
}
