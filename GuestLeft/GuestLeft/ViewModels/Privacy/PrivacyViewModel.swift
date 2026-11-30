import Foundation
import Observation

@Observable
final class PrivacyViewModel {
    let url = URL(string: "https://heritonom.com/privacy/policy")!
    var progress: Double = 0
    var isLoading = true
    var failed = false
    var reloadToken = 0

    var host: String {
        url.host() ?? ""
    }

    func update(progress value: Double) {
        progress = value
    }

    func started() {
        isLoading = true
        failed = false
    }

    func finished() {
        isLoading = false
        progress = 1
    }

    func failedToLoad() {
        guard !failed else { return }
        isLoading = false
        failed = true
        SoundPlayer.shared.play(.nudge)
    }

    func retry() {
        SoundPlayer.shared.play(.tap)
        failed = false
        progress = 0
        reloadToken += 1
    }
}
