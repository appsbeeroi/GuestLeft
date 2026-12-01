import SwiftUI

struct LaunchView: View {
    @State private var model = LaunchViewModel()

    var body: some View {
        ZStack {
            switch model.stage {
            case .intro:
                intro
                    .transition(.opacity.combined(with: .scale(scale: 1.06)))
            case .onboarding:
                OnboardingView(onFinish: model.finishOnboarding)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .scale(scale: 0.94)), removal: .opacity.combined(with: .scale(scale: 1.04))))
            case .main:
                MainView()
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            }
        }
        .background(Color.nightDeep.ignoresSafeArea())
    }

    private var intro: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)
            centerpiece
            wordmark
                .padding(.top, 26)
            subtitle
                .padding(.top, 8)
            Spacer(minLength: 40)
            loader
                .padding(.bottom, 36)
        }
        .padding(.horizontal, Metric.gutter)
        .backdrop(.bgLaunch)
        .task {
            await model.start()
        }
    }

    private var centerpiece: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.candy.opacity(0.55), Color.grape.opacity(0.2), .clear], center: .center, startRadius: 10, endRadius: 170))
                .frame(width: 340, height: 340)
                .scaleEffect(model.glow ? 1.08 : 0.9)
                .opacity(model.glow ? 1 : 0.6)
            sparkles
            HStack(alignment: .bottom, spacing: 0) {
                candle
                Spacer(minLength: 0)
                candle
            }
            .frame(width: 300)
            .offset(y: 46)
            Image(.artCloche)
                .resizable()
                .scaledToFit()
                .frame(width: 230)
                .offset(y: model.clocheDown ? 0 : -260)
                .rotationEffect(.degrees(model.clocheDown ? 0 : -10))
                .opacity(model.clocheDown ? 1 : 0)
        }
        .frame(height: 280)
    }

    private var candle: some View {
        Image(.artCandle)
            .resizable()
            .scaledToFit()
            .frame(height: 96)
            .shadow(color: Color.gold.opacity(model.glow ? 0.7 : 0.3), radius: model.glow ? 18 : 8)
            .opacity(model.clocheDown ? 1 : 0)
    }

    private var sparkles: some View {
        ZStack {
            sparkle(x: -130, y: -110, size: 22, color: .gold, delay: 0)
            sparkle(x: 140, y: -70, size: 16, color: .candySoft, delay: 0.3)
            sparkle(x: 110, y: -140, size: 12, color: .frost, delay: 0.6)
            sparkle(x: -150, y: -10, size: 12, color: .lilac, delay: 0.9)
        }
    }

    private func sparkle(x: CGFloat, y: CGFloat, size: CGFloat, color: Color, delay: Double) -> some View {
        Image(.markSparkle)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .foregroundStyle(color)
            .scaleEffect(model.glow ? 1 : 0.4)
            .opacity(model.glow ? 1 : 0.3)
            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true).delay(delay), value: model.glow)
            .offset(x: x, y: y)
    }

    private var wordmark: some View {
        HStack(spacing: 0) {
            ForEach(Array(model.word.enumerated()), id: \.offset) { index, letter in
                Text(letter)
                    .font(.display(56, .bold))
                    .foregroundStyle(LinearGradient(colors: [.cream, .candySoft], startPoint: .top, endPoint: .bottom))
                    .opacity(model.isLetterShown(index) ? 1 : 0)
                    .offset(y: model.isLetterShown(index) ? 0 : 22)
                    .scaleEffect(model.isLetterShown(index) ? 1 : 0.6, anchor: .bottom)
            }
        }
        .shadow(color: Color.candy.opacity(0.55), radius: 18)
    }

    private var subtitle: some View {
        Text("After the night")
            .font(.copy(18, .bold))
            .kerning(2)
            .foregroundStyle(Color.creamDim)
            .opacity(model.subtitleOn ? 1 : 0)
            .offset(y: model.subtitleOn ? 0 : 10)
    }

    private var loader: some View {
        VStack(spacing: 16) {
            HStack(spacing: 18) {
                ForEach(Array(model.loaderArt.enumerated()), id: \.offset) { index, art in
                    Image(art)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 38)
                        .offset(y: model.bounce ? -8 : 4)
                        .animation(.easeInOut(duration: 0.55).repeatForever(autoreverses: true).delay(Double(index) * 0.18), value: model.bounce)
                }
            }
            Capsule()
                .fill(Color.glass)
                .frame(width: 180, height: 6)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(LinearGradient(colors: [.gold, .candy], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 180 * model.progress, height: 6)
                }
            Text("Setting the table")
                .font(.copy(14, .bold))
                .foregroundStyle(Color.muted)
        }
        .opacity(model.subtitleOn ? 1 : 0)
    }
}
