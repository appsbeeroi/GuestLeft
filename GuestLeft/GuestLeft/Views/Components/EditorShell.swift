import SwiftUI

struct EditorShell<Content: View, Footer: View>: View {
    let title: String
    let backdrop: ImageResource
    let onClose: () -> Void
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    content
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            footer
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background {
                    LinearGradient(colors: [Color.nightDeep.opacity(0), Color.nightDeep.opacity(0.9)], startPoint: .top, endPoint: .center)
                        .ignoresSafeArea()
                }
        }
        .backdrop(backdrop)
    }

    private var header: some View {
        HStack(spacing: 14) {
            OrbButton(icon: .markClose, size: 42, isFilled: false, action: onClose)
            Text(title)
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .frame(maxWidth: .infinity, alignment: .leading)
                .wraps()
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }
}

struct PhotoSlot: View {
    let photo: UIImage?
    let onCamera: () -> Void
    let onLibrary: () -> Void
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            PlateView(photo: photo, size: 112)
            VStack(alignment: .leading, spacing: 10) {
                Text(photo == nil ? "Add a photo" : "Photo on the plate")
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .wraps()
                HStack(spacing: 8) {
                    ChipButton(title: "Camera", icon: .markCamera, isOn: false, action: onCamera)
                    ChipButton(title: "Library", icon: .markPhoto, isOn: false, action: onLibrary)
                }
                if photo != nil {
                    ChipButton(title: "Remove", icon: .markTrash, isOn: false, action: onRemove)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .glassCard()
    }
}
