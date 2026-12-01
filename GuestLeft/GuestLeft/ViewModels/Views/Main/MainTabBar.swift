import SwiftUI

struct MainTabBar: View {
    let model: MainViewModel
    @Namespace private var halo

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(model.tabs) { tab in
                item(tab)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(alignment: .top) {
            ZStack(alignment: .top) {
                plate
                GarlandWire(sag: model.sag)
                    .stroke(LinearGradient(colors: [Color.spruce.opacity(0.35), Color.spruce.opacity(0.7), Color.spruce.opacity(0.35)], startPoint: .leading, endPoint: .trailing), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                    .frame(height: model.sag * 2)
                    .padding(.horizontal, 14)
                    .padding(.top, 12)
            }
        }
    }

    private func item(_ tab: AppTab) -> some View {
        let active = model.isActive(tab)
        return Button {
            model.select(tab)
        } label: {
            VStack(spacing: 0) {
                hanger(tab, active: active)
                    .keyframeAnimator(initialValue: 0.0, trigger: active) { content, angle in
                        content.rotationEffect(.degrees(angle), anchor: .top)
                    } keyframes: { _ in
                        if active {
                            SpringKeyframe(16, duration: 0.18)
                            SpringKeyframe(-11, duration: 0.3)
                            SpringKeyframe(6, duration: 0.3)
                            SpringKeyframe(0, duration: 0.4)
                        } else {
                            SpringKeyframe(0, duration: 0.2)
                        }
                    }
                Text(tab.title)
                    .font(.copy(11, active ? .heavy : .bold))
                    .foregroundStyle(active ? tab.tint : Color.muted)
                    .multilineTextAlignment(.center)
                    .wraps()
                    .padding(.top, 5)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle(scale: 0.9))
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private func hanger(_ tab: AppTab, active: Bool) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.spruce.opacity(0.6))
                .frame(width: 1.2, height: model.drop(for: tab) + (active ? 10 : 3))
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(LinearGradient(colors: [.goldSoft, .gold], startPoint: .top, endPoint: .bottom))
                .frame(width: active ? 12 : 9, height: 5)
            bauble(tab, active: active)
        }
        .animation(.bouncy, value: active)
    }

    private func bauble(_ tab: AppTab, active: Bool) -> some View {
        let size: CGFloat = active ? 48 : 38
        return ZStack {
            if active {
                Circle()
                    .fill(tab.tint.opacity(0.35))
                    .frame(width: 66, height: 66)
                    .blur(radius: 12)
                    .matchedGeometryEffect(id: "halo", in: halo)
                Circle()
                    .fill(RadialGradient(colors: [Color.white.opacity(0.85), tab.tint, tab.deepTint], center: UnitPoint(x: 0.32, y: 0.28), startRadius: 1, endRadius: size * 0.75))
                Circle()
                    .trim(from: 0.58, to: 0.82)
                    .stroke(Color.white.opacity(0.55), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    .padding(6)
            } else {
                Circle()
                    .fill(Color.glass)
                Circle()
                    .strokeBorder(Color.line, lineWidth: 1)
            }
            Image(active ? tab.activeIcon : tab.icon)
                .resizable()
                .scaledToFit()
                .frame(width: active ? 24 : 20, height: active ? 24 : 20)
                .foregroundStyle(active ? (tab == .firstBite ? Color.nightDeep : Color.cream) : Color.creamDim)
        }
        .frame(width: size, height: size)
        .shadow(color: active ? tab.tint.opacity(0.55) : .clear, radius: 10, y: 4)
    }

    private var plate: some View {
        RoundedRectangle(cornerRadius: 34, style: .continuous)
            .fill(LinearGradient(colors: [Color.plum.opacity(0.97), Color.nightDeep.opacity(0.98)], startPoint: .top, endPoint: .bottom))
            .overlay {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .strokeBorder(LinearGradient(colors: [Color.cream.opacity(0.22), Color.line], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
            .shadow(color: Color.nightDeep.opacity(0.7), radius: 24, y: 12)
    }
}
