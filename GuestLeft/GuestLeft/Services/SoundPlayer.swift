import AVFoundation
import UIKit

final class SoundPlayer {
    static let shared = SoundPlayer()

    private var players: [Sound: AVAudioPlayer] = [:]
    private let settings = AppSettings.shared

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        for sound in Sound.allCases {
            guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "m4a"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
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
