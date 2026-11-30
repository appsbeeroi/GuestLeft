import SwiftUI

struct RevealMask: View {
    let progress: CGFloat
    let origin: UnitPoint

    var body: some View {
        GeometryReader { proxy in
            let point = CGPoint(x: origin.x * proxy.size.width, y: origin.y * proxy.size.height)
            let radius = RevealMask.reach(point, in: proxy.size) * progress
            Circle()
                .frame(width: max(radius * 2, 0.1), height: max(radius * 2, 0.1))
                .position(point)
        }
        .ignoresSafeArea()
    }

    static func reach(_ point: CGPoint, in size: CGSize) -> CGFloat {
        let corners = [CGPoint.zero, CGPoint(x: size.width, y: 0), CGPoint(x: 0, y: size.height), CGPoint(x: size.width, y: size.height)]
        return corners.map { hypot($0.x - point.x, $0.y - point.y) }.max() ?? 0
    }
}

struct RevealRing: View {
    let progress: CGFloat
    let origin: UnitPoint
    let tint: Color

    var body: some View {
        GeometryReader { proxy in
            let point = CGPoint(x: origin.x * proxy.size.width, y: origin.y * proxy.size.height)
            let radius = RevealMask.reach(point, in: proxy.size) * progress
            ZStack {
                Circle()
                    .stroke(tint.opacity(0.9 * (1 - progress)), lineWidth: 3)
                Circle()
                    .stroke(tint.opacity(0.35 * (1 - progress)), lineWidth: 26)
                    .blur(radius: 14)
            }
            .frame(width: max(radius * 2, 0.1), height: max(radius * 2, 0.1))
            .position(point)
        }
        .ignoresSafeArea()
    }
}
