import SwiftUI

struct Notice: Identifiable {
    let id = UUID()
    var art: ImageResource
    var title: String
    var message: String
    var confirm: String = "Got it"
    var kind: CandyButton.Kind = .candy
    var cancel: String?
    var action: (() -> Void)?
}

struct NoticeLayer: ViewModifier {
    @Binding var notice: Notice?

    func body(content: Content) -> some View {
        content.overlay {
            ZStack {
                if notice != nil {
                    Color.scrim
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .onTapGesture { dismiss() }
                }
                if let notice {
                    card(notice)
                        .transition(.asymmetric(insertion: .scale(scale: 0.7).combined(with: .opacity).combined(with: .offset(y: 60)), removal: .scale(scale: 0.9).combined(with: .opacity)))
                        .id(notice.id)
                }
            }
            .animation(.bouncy, value: notice?.id)
        }
        .onChange(of: notice?.id) { _, new in
            if new != nil {
                SoundPlayer.shared.play(.notice)
            }
        }
    }

    private func card(_ notice: Notice) -> some View {
        VStack(spacing: 16) {
            Image(notice.art)
                .resizable()
                .scaledToFit()
                .frame(width: 78, height: 78)
                .rotationEffect(.degrees(-8))
                .padding(.top, -60)
                .shadow(color: .nightDeep.opacity(0.6), radius: 12, y: 8)
            Text(notice.title)
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            Text(notice.message)
                .font(.copy(16))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
            VStack(spacing: 10) {
                CandyButton(title: notice.confirm, kind: notice.kind) {
                    let action = notice.action
                    dismiss()
                    action?()
                }
                if let cancel = notice.cancel {
                    Button {
                        dismiss()
                    } label: {
                        Text(cancel)
                            .font(.copy(16, .bold))
                            .foregroundStyle(Color.creamDim)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.top, 4)
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .padding(.bottom, 20)
        .glassCard(radius: 34, fill: .plumRaised, glow: .candy)
        .padding(.horizontal, 30)
    }

    private func dismiss() {
        notice = nil
    }
}

extension View {
    func notice(_ notice: Binding<Notice?>) -> some View {
        modifier(NoticeLayer(notice: notice))
    }
}
