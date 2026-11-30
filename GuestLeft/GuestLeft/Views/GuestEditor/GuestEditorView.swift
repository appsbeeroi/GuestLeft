import SwiftUI

struct GuestEditorView: View {
    @State private var model: GuestEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(guestID: UUID?) {
        _model = State(initialValue: GuestEditorViewModel(guestID: guestID))
    }

    var body: some View {
        EditorShell(title: model.title, backdrop: .bgGuests, onClose: { dismiss() }) {
            preview
            FieldBox(title: "Name", prompt: "Guest name", text: $model.name)
            FieldBox(title: "How they left", prompt: "Took the last tram home", text: $model.note, isMultiline: true)
            picker
        } footer: {
            CandyButton(title: "Save guest", icon: .markCheck, kind: .gold) {
                model.save()
            }
        }
        .notice($model.notice)
        .onChange(of: model.didFinish) { _, done in
            if done { dismiss() }
        }
    }

    private var preview: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(Color.spruce.opacity(0.6))
                .frame(width: 1.5, height: 30)
            ZStack {
                Image(model.ornament.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 130)
                Text(model.initial)
                    .font(.display(40, .bold))
                    .foregroundStyle(Color.cream)
                    .shadow(color: .nightDeep.opacity(0.5), radius: 4)
                    .offset(y: 14)
            }
            .id(model.ornament)
            .transition(.scale(scale: 0.6).combined(with: .opacity))
        }
        .frame(maxWidth: .infinity)
        .keyframeAnimator(initialValue: 0.0, trigger: model.ornament) { content, angle in
            content.rotationEffect(.degrees(angle), anchor: .top)
        } keyframes: { _ in
            SpringKeyframe(12, duration: 0.2)
            SpringKeyframe(-8, duration: 0.3)
            SpringKeyframe(4, duration: 0.3)
            SpringKeyframe(0, duration: 0.4)
        }
    }

    private var picker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Their ornament")
            HStack(spacing: 10) {
                ForEach(Ornament.allCases) { ornament in
                    Button {
                        model.pick(ornament)
                    } label: {
                        VStack(spacing: 6) {
                            Image(ornament.art)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 52)
                            Text(ornament.title)
                                .font(.copy(12, .bold))
                                .foregroundStyle(model.ornament == ornament ? Color.cream : Color.muted)
                        }
                        .padding(.vertical, 10)
                        .frame(maxWidth: .infinity)
                        .background {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(model.ornament == ornament ? Color.plumRaised : Color.glass)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(model.ornament == ornament ? Color.gold.opacity(0.7) : Color.line, lineWidth: 1)
                                }
                        }
                    }
                    .buttonStyle(PressStyle(scale: 0.9))
                }
            }
        }
    }
}
