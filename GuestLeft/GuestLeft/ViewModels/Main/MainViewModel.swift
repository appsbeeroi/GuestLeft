import SwiftUI
import Observation

@Observable
final class MainViewModel {
    let tabs = AppTab.allCases
    let sag: CGFloat = 12

    var selected: AppTab = .table
    var leaving: AppTab?
    var reveal: CGFloat = 1

    func select(_ tab: AppTab) {
        guard tab != selected else { return }
        SoundPlayer.shared.play(.tab)
        leaving = selected
        reveal = 0
        selected = tab
        DispatchQueue.main.async { [weak self] in
            withAnimation(.easeInOut(duration: 0.66)) {
                self?.reveal = 1
            } completion: {
                guard let self, self.reveal >= 1 else { return }
                self.leaving = nil
            }
        }
    }

    func isActive(_ tab: AppTab) -> Bool {
        tab == selected
    }

    func isShown(_ tab: AppTab) -> Bool {
        tab == selected || tab == leaving
    }

    func isLeaving(_ tab: AppTab) -> Bool {
        tab == leaving
    }

    func layer(_ tab: AppTab) -> Double {
        if tab == selected { return 2 }
        if tab == leaving { return 1 }
        return 0
    }

    func progress(for tab: AppTab) -> CGFloat {
        tab == selected ? reveal : 1
    }

    var isRevealing: Bool {
        leaving != nil && reveal < 1
    }

    var origin: UnitPoint {
        UnitPoint(x: (Double(selected.rawValue) + 0.5) / Double(tabs.count), y: 0.97)
    }

    func drop(for tab: AppTab) -> CGFloat {
        let t = (CGFloat(tab.rawValue) + 0.5) / CGFloat(tabs.count)
        return 4 * sag * t * (1 - t)
    }
}
