import SwiftUI
import Observation

@Observable
final class LaunchViewModel {
    enum Stage {
        case intro
        case onboarding
        case main
    }

    var stage: Stage = .intro
    var clocheDown = false
    var glow = false
    var letters = 0
    var subtitleOn = false
    var progress: CGFloat = 0
    var bounce = false

    let word = Array("GuestLeft").map(String.init)
    let loaderArt: [ImageResource] = [.artOrnamentCandy, .artOrnamentGold, .artOrnamentFrost]

    @ObservationIgnored private var started = false
    @ObservationIgnored private let settings = AppSettings.shared

    func start() async {
        guard !started else { return }
        started = true
        _ = LeftoverStore.shared
        SoundPlayer.shared.play(.launch)
        withAnimation(.spring(response: 0.8, dampingFraction: 0.62)) {
            clocheDown = true
        }
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
            glow = true
        }
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
            bounce = true
        }
        try? await Task.sleep(for: .milliseconds(420))
        for index in 1...word.count {
            withAnimation(.bouncy) {
                letters = index
            }
            try? await Task.sleep(for: .milliseconds(70))
        }
        withAnimation(.soft) {
            subtitleOn = true
        }
        withAnimation(.easeInOut(duration: 1.4)) {
            progress = 1
        }
        try? await Task.sleep(for: .milliseconds(1700))
        withAnimation(.easeInOut(duration: 0.7)) {
            stage = settings.hasOnboarded ? .main : .onboarding
        }
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.7)) {
            stage = .main
        }
    }

    func isLetterShown(_ index: Int) -> Bool {
        index < letters
    }
}
