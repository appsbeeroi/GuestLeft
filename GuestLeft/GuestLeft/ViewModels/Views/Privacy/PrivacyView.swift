import SwiftUI

struct PrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var glass = PlatterGlass(backdrop: .white)

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                PlatterPane(glass: glass)
                    .ignoresSafeArea(edges: .bottom)
                if !glass.settled && !glass.failed {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.black)
                        .controlSize(.large)
                }
            }
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear {
            glass.open(PrivacyViewModel.page)
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text("Privacy Policy")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.black)
            Spacer()
            Button("Done") {
                SoundPlayer.shared.play(.tap)
                dismiss()
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.black)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.white)
    }
}
