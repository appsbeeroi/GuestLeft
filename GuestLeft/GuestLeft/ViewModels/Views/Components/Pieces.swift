import SwiftUI

struct ScreenHeader<Trailing: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var trailing: Trailing

    @Environment(\.tableTight) private var tight

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.display(tight ? 26 : 32, .bold))
                    .foregroundStyle(Color.cream)
                    .wraps()
                Text(subtitle)
                    .font(.copy(15, .semibold))
                    .foregroundStyle(Color.creamDim)
                    .contentTransition(.numericText())
                    .wraps()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, tight ? 10 : 16)
        .padding(.bottom, tight ? 8 : 12)
    }
}

struct PlateView: View {
    var photo: UIImage?
    var size: CGFloat

    var body: some View {
        ZStack {
            Image(.artPlate)
                .resizable()
                .scaledToFit()
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size * 0.62, height: size * 0.62)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.7), lineWidth: max(1, size * 0.012)))
                    .offset(y: -size * 0.012)
            }
        }
        .frame(width: size, height: size)
    }
}

struct EmptyShelf: View {
    let art: ImageResource
    let title: String
    let message: String
    var actionTitle: String?
    var actionIcon: ImageResource = .markPlus
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(height: 130)
            Text(title)
                .font(.display(22, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            Text(message)
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
            if let actionTitle, let action {
                CandyButton(title: actionTitle, icon: actionIcon, kind: .gold, action: action)
                    .padding(.top, 6)
                    .padding(.horizontal, 30)
            }
        }
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .glassCard(radius: 30)
    }
}

struct SectionTitle: View {
    let title: String
    var detail: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.display(20, .semibold))
                .foregroundStyle(Color.cream)
                .wraps()
            Spacer(minLength: 8)
            if let detail {
                Text(detail)
                    .font(.copy(13, .bold))
                    .foregroundStyle(Color.muted)
                    .multilineTextAlignment(.trailing)
                    .wraps()
            }
        }
    }
}

struct PortionDots: View {
    let home: Int
    let total: Int
    var tint: Color = .candy

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<min(total, 12), id: \.self) { index in
                Circle()
                    .fill(index < home ? tint : Color.glass)
                    .overlay(Circle().strokeBorder(index < home ? Color.cream.opacity(0.3) : Color.line, lineWidth: 1))
                    .frame(width: 9, height: 9)
            }
            if total > 12 {
                Text("+\(total - 12)")
                    .font(.copy(11, .heavy))
                    .foregroundStyle(Color.muted)
            }
        }
    }
}

struct Tag: View {
    let icon: ImageResource
    let text: String
    var tint: Color = .creamDim

    var body: some View {
        HStack(spacing: 5) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 13, height: 13)
            Text(text)
                .font(.copy(13, .bold))
                .wraps()
        }
        .foregroundStyle(tint)
    }
}

struct StatTile: View {
    let art: ImageResource
    let value: Int
    let title: String

    var body: some View {
        VStack(spacing: 6) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(height: 40)
            Text("\(value)")
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .contentTransition(.numericText(value: Double(value)))
            Text(title)
                .font(.copy(12, .bold))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassCard(radius: 22)
    }
}
