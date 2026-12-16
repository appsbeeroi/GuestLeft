import SwiftUI

struct OnboardingView: View {
    @State private var model: OnboardingViewModel
    @Environment(\.tableTight) private var tight

    init(onFinish: @escaping () -> Void) {
        _model = State(initialValue: OnboardingViewModel(onFinish: onFinish))
    }

    var body: some View {
        VStack(spacing: 0) {
            candles
                .padding(.top, 16)
            cards
                .padding(.top, 18)
            controls
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 12)
        }
        .backdrop(.bgOnboarding)
        .notice($model.notice)
    }

    private var candles: some View {
        HStack(spacing: 26) {
            ForEach(model.pages) { page in
                Image(.artCandle)
                    .resizable()
                    .scaledToFit()
                    .frame(height: tight ? 48 : 64)
                    .saturation(model.isLit(page.id) ? 1 : 0)
                    .opacity(model.isLit(page.id) ? 1 : 0.35)
                    .shadow(color: Color.gold.opacity(model.isLit(page.id) ? 0.7 : 0), radius: 14)
                    .scaleEffect(page.id == model.index ? 1.12 : 1)
                    .animation(.bouncy, value: model.index)
            }
        }
    }

    private var cards: some View {
        ZStack {
            ForEach(model.pages) { page in
                card(page)
                    .offset(x: model.offset(for: page.id), y: model.lift(for: page.id))
                    .scaleEffect(model.scale(for: page.id))
                    .rotationEffect(.degrees(model.tilt(for: page.id)))
                    .opacity(page.id < model.index ? 0 : 1)
                    .zIndex(model.layer(for: page.id))
                    .allowsHitTesting(page.id == model.index)
            }
        }
        .padding(.horizontal, Metric.gutter)
        .frame(maxHeight: .infinity)
        .gesture(
            DragGesture(minimumDistance: 24)
                .onChanged { model.dragChanged($0.translation.width) }
                .onEnded { model.dragEnded($0.translation.width) }
        )
    }

    private func card(_ page: OnboardingViewModel.Page) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            fold(page)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    art(for: page.id)
                        .frame(maxWidth: .infinity)
                        .frame(height: page.id == 2 ? 0 : (tight ? 150 : 210))
                        .opacity(page.id == 2 ? 0 : 1)
                    Text(page.title)
                        .font(.display(tight ? 26 : 32, .bold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Text(page.message)
                        .font(.copy(17))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                    if page.id == 2 {
                        hostForm
                    }
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 22)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .glassCard(radius: 34, fill: .plumRaised, glow: .candy)
        .background {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(Color.nightDeep)
        }
    }

    private func fold(_ page: OnboardingViewModel.Page) -> some View {
        HStack {
            Text(page.kicker.uppercased())
                .font(.copy(12, .heavy))
                .kerning(1.6)
                .foregroundStyle(Color.gold)
            Spacer()
            Image(.markSparkle)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.gold)
        }
        .padding(.horizontal, 22)
        .padding(.top, 18)
        .padding(.bottom, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(LinearGradient(colors: [.clear, .gold.opacity(0.6), .clear], startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private func art(for page: Int) -> some View {
        switch page {
        case 0:
            tinsArt
        case 1:
            sharesArt
        default:
            EmptyView()
        }
    }

    private var tinsArt: some View {
        ZStack {
            Image(.artOrnamentFrost)
                .resizable()
                .scaledToFit()
                .frame(height: 70)
                .offset(x: -110, y: -50)
            Image(.artOrnamentCandy)
                .resizable()
                .scaledToFit()
                .frame(height: 56)
                .offset(x: 112, y: -66)
            Image(.artTin)
                .resizable()
                .scaledToFit()
                .frame(height: 150)
                .rotationEffect(.degrees(-6))
                .offset(x: -30, y: 18)
            Image(.artTin)
                .resizable()
                .scaledToFit()
                .frame(height: 118)
                .rotationEffect(.degrees(8))
                .offset(x: 70, y: 36)
        }
    }

    private var sharesArt: some View {
        ZStack {
            Image(.artPlate)
                .resizable()
                .scaledToFit()
                .frame(height: 170)
            Image(.sealSent)
                .resizable()
                .scaledToFit()
                .frame(width: 70)
                .rotationEffect(.degrees(-12))
                .offset(x: -96, y: 52)
            Image(.sealAte)
                .resizable()
                .scaledToFit()
                .frame(width: 66)
                .rotationEffect(.degrees(10))
                .offset(x: 100, y: -44)
            Image(.sealHome)
                .resizable()
                .scaledToFit()
                .frame(width: 58)
                .rotationEffect(.degrees(-4))
                .offset(x: 88, y: 66)
        }
    }

    private var hostForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            FieldBox(title: "Your name", prompt: "Who is hosting", text: $model.host)
            VStack(alignment: .leading, spacing: 8) {
                Text("NIGHT DATE")
                    .font(.copy(12, .heavy))
                    .kerning(1.2)
                    .foregroundStyle(Color.muted)
                DayStrip(selection: $model.nightDate, start: model.stripStart, count: 30)
                    .padding(.horizontal, -22)
            }
            CountStepper(title: "Seats at the table", caption: "You can change this later", value: $model.seats, range: 1...24)
        }
        .padding(.top, 6)
    }

    private var controls: some View {
        HStack(spacing: 12) {
            if model.index > 0 {
                OrbButton(icon: .markBack, size: 56, isFilled: false) {
                    model.back()
                }
                .transition(.scale.combined(with: .opacity))
            }
            CandyButton(title: model.primaryTitle, icon: model.isLast ? .markSparkle : .markForward, kind: model.isLast ? .gold : .candy) {
                model.primary()
            }
        }
        .animation(.bouncy, value: model.index)
        .padding(.top, 16)
    }
}
