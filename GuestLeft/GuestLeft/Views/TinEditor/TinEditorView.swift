import PhotosUI
import SwiftUI

struct TinEditorView: View {
    @State private var model: TinEditorViewModel
    @Environment(\.dismiss) private var dismiss

    init(tinID: UUID?) {
        _model = State(initialValue: TinEditorViewModel(tinID: tinID))
    }

    var body: some View {
        EditorShell(title: model.title, backdrop: .bgTins, onClose: { dismiss() }) {
            preview
            if model.isExisting {
                status
            }
            FieldBox(title: "Label", prompt: "Cake tin", text: $model.label)
            PhotoSlot(photo: model.photo.image, onCamera: model.camera, onLibrary: model.photo.openLibrary, onRemove: model.photo.remove)
            holderBlock
            dishBlock
            returnBlock
            FieldBox(title: "Note", prompt: "Blue lid, glass jar", text: $model.note, isMultiline: true)
            if model.isExisting {
                CandyButton(title: "Remove tin", icon: .markTrash, kind: .glass) {
                    model.delete()
                }
            }
        } footer: {
            CandyButton(title: "Save tin", icon: .markCheck, kind: .gold) {
                model.save()
            }
        }
        .photosPicker(isPresented: $model.photo.showLibrary, selection: $model.photo.item, matching: .images)
        .fullScreenCover(isPresented: $model.photo.showCamera) {
            CameraPicker { model.photo.take($0) }
                .ignoresSafeArea()
        }
        .notice($model.notice)
        .onChange(of: model.didFinish) { _, done in
            if done { dismiss() }
        }
    }

    private var preview: some View {
        ZStack {
            Image(.artTin)
                .resizable()
                .scaledToFit()
                .frame(height: 170)
            Text(model.preview)
                .font(.display(15, .semibold))
                .foregroundStyle(Color.nightDeep)
                .multilineTextAlignment(.center)
                .frame(width: 66)
                .wraps()
                .rotationEffect(.degrees(-3))
                .offset(y: -6)
        }
        .frame(maxWidth: .infinity)
    }

    private var status: some View {
        HStack(spacing: 14) {
            if model.isBack {
                Image(.sealHome)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 52)
                Text("Back on the shelf")
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wraps()
                ChipButton(title: "Send out", icon: .markHandoff, isOn: false) {
                    model.sendOut()
                }
            } else {
                SealButton(seal: .sealHome, title: "It came back", size: 56) {
                    model.cameBack()
                }
                Text("Tap the seal when the tin is home again.")
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wraps()
            }
        }
        .padding(14)
        .glassCard(glow: .frost)
    }

    private var holderBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Who has it")
            FlowLayout {
                ChipButton(title: "With us", icon: .markCounter, isOn: model.holderID == nil, tint: .spruce) {
                    model.pickHolder(nil)
                }
                ForEach(model.guests) { guest in
                    ChipButton(title: guest.name, icon: .markSeat, isOn: model.holderID == guest.id, tint: .grape) {
                        model.pickHolder(guest.id)
                    }
                }
            }
        }
    }

    private var dishBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "What is inside")
            FlowLayout {
                ChipButton(title: "Not set", isOn: model.dishID == nil, tint: .muted) {
                    model.pickDish(nil)
                }
                ForEach(model.dishes) { dish in
                    ChipButton(title: dish.name, icon: dish.place.icon, isOn: model.dishID == dish.id, tint: .candy) {
                        model.pickDish(dish.id)
                    }
                }
            }
        }
    }

    private var returnBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(.markCalendar)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(Color.frost)
                Text("Return date")
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
                OrnamentToggle(isOn: $model.hasReturn, tint: .frost)
            }
            .padding(14)
            .glassCard(radius: 22)
            if model.hasReturn {
                DayStrip(selection: $model.returnBy, start: model.stripStart, count: 50, tint: .frost)
                    .padding(.horizontal, -Metric.gutter)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.soft, value: model.hasReturn)
    }
}
