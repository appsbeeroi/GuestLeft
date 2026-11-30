import SwiftUI

struct PrivacyView: View {
    @State private var model = PrivacyViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.top, 16)
            progressBar
            page
        }
        .background(Color.nightDeep.ignoresSafeArea())
    }

    private var header: some View {
        HStack(spacing: 12) {
            OrbButton(icon: .markBack, tint: .spruce, size: 44, isFilled: false) {
                SoundPlayer.shared.play(.tap)
                dismiss()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Privacy Policy")
                    .font(.display(22, .bold))
                    .foregroundStyle(Color.cream)
                HStack(spacing: 5) {
                    Image(.markShield)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 11, height: 11)
                    Text(model.host)
                        .font(.copy(12, .bold))
                }
                .foregroundStyle(Color.spruce)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.bottom, 12)
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(LinearGradient(colors: [.goldSoft, .gold, .candy], startPoint: .leading, endPoint: .trailing))
                .frame(width: proxy.size.width * model.progress)
                .shadow(color: Color.gold.opacity(0.6), radius: 6)
        }
        .frame(height: 3)
        .opacity(model.isLoading ? 1 : 0)
        .animation(.soft, value: model.progress)
        .animation(.soft, value: model.isLoading)
    }

    private var page: some View {
        ZStack {
            PolicyWebView(url: model.url, model: model)
                .id(model.reloadToken)
                .opacity(model.failed ? 0 : 1)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: Metric.radius, topTrailingRadius: Metric.radius, style: .continuous))
                .ignoresSafeArea(edges: .bottom)
            if model.isLoading && model.progress < 0.3 {
                loading
            }
            if model.failed {
                failure
            }
        }
    }

    private var loading: some View {
        VStack(spacing: 14) {
            Image(.markShield)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundStyle(Color.spruce)
            Text("Opening the policy")
                .font(.copy(15, .bold))
                .foregroundStyle(Color.creamDim)
        }
    }

    private var failure: some View {
        VStack(spacing: 18) {
            Image(.artCloche)
                .resizable()
                .scaledToFit()
                .frame(width: 120)
            Text("The page did not open")
                .font(.display(22, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            Text("Check your connection and try once more.")
                .font(.copy(15))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
            CandyButton(title: "Try again", icon: .markForward, kind: .gold) {
                model.retry()
            }
        }
        .padding(.horizontal, 36)
    }
}
