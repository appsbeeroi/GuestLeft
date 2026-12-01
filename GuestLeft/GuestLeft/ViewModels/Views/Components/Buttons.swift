import SwiftUI

struct CandyButton: View {
    enum Kind {
        case candy
        case gold
        case glass
        case danger

        var colors: [Color] {
            switch self {
            case .candy: [.candySoft, .candy, .berry]
            case .gold: [.goldSoft, .gold, .gold]
            case .glass: [.plumRaised, .plum, .plum]
            case .danger: [.berry, .berry, .plum]
            }
        }

        var ink: Color {
            switch self {
            case .gold: .nightDeep
            default: .cream
            }
        }
    }

    let title: String
    var icon: ImageResource?
    var kind: Kind = .candy
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                }
                Text(title)
                    .font(.display(18, .semibold))
                    .multilineTextAlignment(.center)
                    .wraps()
            }
            .foregroundStyle(kind.ink)
            .padding(.vertical, 16)
            .padding(.horizontal, 22)
            .frame(maxWidth: .infinity)
            .background(capsule)
        }
        .buttonStyle(PressStyle())
        .opacity(isEnabled ? 1 : 0.45)
        .disabled(!isEnabled)
    }

    private var capsule: some View {
        Capsule(style: .continuous)
            .fill(LinearGradient(colors: kind.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(alignment: .top) {
                Capsule(style: .continuous)
                    .fill(LinearGradient(colors: [Color.white.opacity(0.35), .clear], startPoint: .top, endPoint: .center))
                    .padding(2)
            }
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(Color.cream.opacity(kind == .glass ? 0.18 : 0.3), lineWidth: 1)
            }
            .shadow(color: (kind == .glass ? Color.nightDeep : kind.colors[1]).opacity(0.45), radius: 16, y: 8)
    }
}

struct OrbButton: View {
    let icon: ImageResource
    var tint: Color = .candy
    var size: CGFloat = 46
    var isFilled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(isFilled ? AnyShapeStyle(RadialGradient(colors: [tint.opacity(0.95), tint.opacity(0.7)], center: .topLeading, startRadius: 2, endRadius: size)) : AnyShapeStyle(Color.glass))
                Circle()
                    .fill(LinearGradient(colors: [Color.white.opacity(isFilled ? 0.38 : 0.1), .clear], startPoint: .top, endPoint: .center))
                    .padding(2)
                Circle()
                    .strokeBorder(Color.cream.opacity(isFilled ? 0.35 : 0.16), lineWidth: 1)
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.44, height: size * 0.44)
                    .foregroundStyle(isFilled && tint == .gold ? Color.nightDeep : Color.cream)
            }
            .frame(width: size, height: size)
            .shadow(color: isFilled ? tint.opacity(0.45) : .clear, radius: 10, y: 5)
        }
        .buttonStyle(PressStyle(scale: 0.88))
    }
}

struct ChipButton: View {
    let title: String
    var icon: ImageResource?
    var isOn: Bool
    var tint: Color = .candy
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let icon {
                    Image(icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                }
                Text(title)
                    .font(.copy(14, .bold))
                    .wraps()
            }
            .foregroundStyle(isOn ? (tint == .gold ? Color.nightDeep : Color.cream) : Color.creamDim)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background {
                Capsule(style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [tint, tint.opacity(0.75)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.glass))
                    .overlay {
                        Capsule(style: .continuous)
                            .strokeBorder(isOn ? Color.cream.opacity(0.3) : Color.line, lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressStyle(scale: 0.92))
        .animation(.soft, value: isOn)
    }
}

struct SealButton: View {
    let seal: ImageResource
    let title: String
    var size: CGFloat = 62
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(seal)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                Text(title)
                    .font(.copy(13, .bold))
                    .foregroundStyle(Color.cream)
                    .multilineTextAlignment(.center)
                    .wraps()
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(PressStyle(scale: 0.86))
    }
}

struct RowButton: View {
    let icon: ImageResource
    let title: String
    var detail: String?
    var tint: Color = .lilac
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(icon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(tint)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(tint.opacity(0.14)))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.copy(16, .bold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    if let detail {
                        Text(detail)
                            .font(.copy(13))
                            .foregroundStyle(Color.creamDim)
                            .wraps()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(.markForward)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundStyle(Color.muted)
            }
            .padding(14)
            .glassCard(radius: 22)
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }
}
