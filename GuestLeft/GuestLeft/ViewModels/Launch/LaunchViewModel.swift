import SwiftUI
import Combine
import AppsFlyerLib

@MainActor
final class LaunchViewModel: ObservableObject {
    enum Stage: Equatable {
        case intro
        case onboarding
        case main
    }

    enum Lane: Equatable {
        case preparing
        case native
        case page
    }

    @Published private(set) var stage: Stage = .intro
    @Published private(set) var lane: Lane = .preparing
    @Published private(set) var holding = false
    @Published var clocheDown = false
    @Published var glow = false
    @Published var letters = 0
    @Published var subtitleOn = false
    @Published var bounce = false
    @Published private(set) var progress: Double = 0

    let word = Array("GuestLeft").map(String.init)
    let loaderArt: [ImageResource] = [.artOrnamentCandy, .artOrnamentGold, .artOrnamentFrost]
    let glass = PlatterGlass()

    var subtitle: String {
        PlatterTuning.nightTagline
    }

    private let settings = AppSettings.shared
    private var started = false
    private var arrival: Arrival = .none

    init() {
        glass.onClose = { [weak self] in
            self?.closePage()
        }
        if let kept = CrumbKeep.kept {
            arrival = .page(kept)
            glass.open(kept)
            lane = .page
        }
    }

    func start() async {
        guard !started else { return }
        started = true
        _ = LeftoverStore.shared
        SoundPlayer.shared.play(.launch)
        runVisuals()
        if case .page = lane {
            await wakeOnly()
            return
        }
        holding = true
        Task { await depart() }
        Task { await runMeter() }
    }

    func finishOnboarding() {
        withAnimation(.easeInOut(duration: 0.7)) {
            stage = .main
        }
    }

    func isLetterShown(_ index: Int) -> Bool {
        index < letters
    }

    private func runVisuals() {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.62)) {
            clocheDown = true
        }
        withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
            glow = true
        }
        withAnimation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true)) {
            bounce = true
        }
        Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(for: .milliseconds(420))
            for index in 1...word.count {
                withAnimation(.bouncy) {
                    self.letters = index
                }
                try? await Task.sleep(for: .milliseconds(70))
            }
            withAnimation(.soft) {
                self.subtitleOn = true
            }
        }
    }

    private func depart() async {
        let mark = await TableConsent.mark()
        ring()
        if let kept = CrumbKeep.kept {
            accept(kept)
            return
        }
        let watch = Task { [weak self] in
            try? await Task.sleep(for: .seconds(20))
            guard !Task.isCancelled else { return }
            self?.giveUp()
        }
        let found = await PlatterSounding.listen(mark)
        watch.cancel()
        if let found {
            accept(found)
        } else {
            giveUp()
        }
    }

    private func wakeOnly() async {
        _ = await TableConsent.mark()
        ring()
    }

    private func ring() {
        let identity = AppsFlyerLib.shared().getAppsFlyerUID()
        TableBell.bind(identity)
        TableBell.ask()
    }

    private func accept(_ page: URL) {
        guard case .none = arrival else { return }
        arrival = .page(page)
        CrumbKeep.keep(page)
        glass.open(page)
        lane = .page
    }

    private func giveUp() {
        guard case .none = arrival else { return }
        arrival = .native
    }

    private func runMeter() async {
        let began = Date()
        var lastTick = began
        while true {
            try? await Task.sleep(for: .milliseconds(33))
            if Task.isCancelled { return }
            let now = Date()
            let elapsed = now.timeIntervalSince(began)
            let step = now.timeIntervalSince(lastTick)
            lastTick = now
            if destinationReady {
                progress += (1 - progress) * min(1, step / 0.45)
                if progress >= 0.997 {
                    progress = 1
                    reveal()
                    return
                }
            } else {
                let aimed = 0.92 * (1 - exp(-elapsed / 7))
                if aimed > progress { progress = aimed }
            }
        }
    }

    private var destinationReady: Bool {
        switch arrival {
        case .none: false
        case .native: true
        case .page: glass.settled || glass.failed
        }
    }

    private func reveal() {
        holding = false
        if case .native = arrival {
            openNative()
            lane = .native
        }
    }

    private func closePage() {
        CrumbKeep.release()
        openNative()
        lane = .native
        holding = false
    }

    private func openNative() {
        stage = settings.hasOnboarded ? .main : .onboarding
    }
}

private enum Arrival: Equatable {
    case none
    case native
    case page(URL)
}
