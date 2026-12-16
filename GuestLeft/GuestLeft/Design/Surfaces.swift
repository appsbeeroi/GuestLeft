import SwiftUI

enum Metric {
    static let gutter: CGFloat = 20
    static let tabClearance: CGFloat = 132
    static let radius: CGFloat = 26
}

extension Animation {
    static let soft = Animation.spring(response: 0.45, dampingFraction: 0.84)
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.62)
}

struct GlassCard: ViewModifier {
    var radius: CGFloat
    var fill: Color
    var glow: Color?

    func body(content: Content) -> some View {
        content.background {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(LinearGradient(colors: [fill.opacity(0.92), Color.nightDeep.opacity(0.88)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(LinearGradient(colors: [(glow ?? .cream).opacity(0.32), Color.line], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                }
                .shadow(color: (glow ?? .nightDeep).opacity(glow == nil ? 0.55 : 0.28), radius: 18, y: 10)
        }
    }
}

struct Backdrop: ViewModifier {
    let image: ImageResource

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Image(image)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .background(Color.night.ignoresSafeArea())
    }
}

struct PressStyle: ButtonStyle {
    var scale: CGFloat = 0.95

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(.spring(response: 0.28, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

private struct TableTightKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var tableTight: Bool {
        get { self[TableTightKey.self] }
        set { self[TableTightKey.self] = newValue }
    }
}

struct TableMeasure: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content
                .environment(\.tableTight, proxy.size.height > 0 && proxy.size.height < 740)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

extension View {
    func glassCard(radius: CGFloat = Metric.radius, fill: Color = .plum, glow: Color? = nil) -> some View {
        modifier(GlassCard(radius: radius, fill: fill, glow: glow))
    }

    func backdrop(_ image: ImageResource) -> some View {
        modifier(Backdrop(image: image))
    }

    func wraps() -> some View {
        fixedSize(horizontal: false, vertical: true)
    }
}
