import SwiftUI

struct MainView: View {
    @State private var model = MainViewModel()

    var body: some View {
        ZStack(alignment: .bottom) {
            screens
            ring
            MainTabBar(model: model)
                .padding(.horizontal, 12)
                .padding(.bottom, 4)
                .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .background(Color.nightDeep.ignoresSafeArea())
    }

    private var screens: some View {
        ZStack {
            ForEach(model.tabs) { tab in
                screen(tab)
                    .opacity(model.isShown(tab) ? 1 : 0)
                    .allowsHitTesting(model.isActive(tab))
                    .scaleEffect(model.isLeaving(tab) ? 1 - 0.06 * model.reveal : 1)
                    .blur(radius: model.isLeaving(tab) ? 10 * model.reveal : 0)
                    .mask {
                        RevealMask(progress: model.progress(for: tab), origin: model.origin)
                    }
                    .zIndex(model.layer(tab))
            }
        }
    }

    private var ring: some View {
        RevealRing(progress: model.reveal, origin: model.origin, tint: model.selected.tint)
            .opacity(model.isRevealing ? 1 : 0)
            .allowsHitTesting(false)
    }

    @ViewBuilder
    private func screen(_ tab: AppTab) -> some View {
        switch tab {
        case .table:
            TableView()
        case .guests:
            GuestsView()
        case .tins:
            TinsView()
        case .firstBite:
            FirstBiteView()
        case .sideboard:
            SideboardView()
        }
    }
}
