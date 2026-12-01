import SwiftUI

struct GuestDetailView: View {
    @State private var model: GuestDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(guestID: UUID) {
        _model = State(initialValue: GuestDetailViewModel(guestID: guestID))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let guest = model.guest {
                ScrollView {
                    VStack(spacing: 22) {
                        hero(guest)
                        stats
                        CandyButton(title: "Hand a dish", icon: .markHandoff) {
                            model.hand()
                        }
                        taken
                        tins(guest)
                        CandyButton(title: "Remove guest", icon: .markTrash, kind: .glass) {
                            model.delete()
                        }
                    }
                    .padding(.horizontal, Metric.gutter)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
            } else {
                Spacer()
            }
        }
        .backdrop(.bgGuests)
        .fullScreenCover(item: $model.editor) { route in
            GuestEditorView(guestID: route.itemID)
        }
        .fullScreenCover(item: $model.handing) { route in
            HandDishView(mode: route.mode)
        }
        .fullScreenCover(item: $model.tinEditor) { route in
            TinEditorView(tinID: route.itemID)
        }
        .notice($model.notice)
        .onChange(of: model.shouldClose) { _, close in
            if close { dismiss() }
        }
        .onAppear {
            model.startSwing()
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            OrbButton(icon: .markClose, size: 42, isFilled: false) {
                dismiss()
            }
            Text("Place card")
                .font(.display(22, .bold))
                .foregroundStyle(Color.cream)
                .frame(maxWidth: .infinity)
                .wraps()
            OrbButton(icon: .markEdit, tint: .grape, size: 42) {
                model.edit()
            }
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private func hero(_ guest: Guest) -> some View {
        VStack(spacing: 10) {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.spruce.opacity(0.6))
                    .frame(width: 1.5, height: 26)
                ZStack {
                    Image(guest.ornament.art)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 140)
                    Text(guest.initial)
                        .font(.display(44, .bold))
                        .foregroundStyle(Color.cream)
                        .shadow(color: .nightDeep.opacity(0.5), radius: 4)
                        .offset(y: 16)
                }
            }
            .rotationEffect(.degrees(model.swing ? 4 : -4), anchor: .top)
            Text(guest.name)
                .font(.display(32, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            if !guest.note.isEmpty {
                Text(guest.note)
                    .font(.copy(16))
                    .foregroundStyle(Color.creamDim)
                    .multilineTextAlignment(.center)
                    .wraps()
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var stats: some View {
        HStack(spacing: 8) {
            StatTile(art: .artOrnamentCandy, value: model.portions, title: "Portions")
            StatTile(art: .artOrnamentGold, value: model.dishCount, title: "Dishes")
            StatTile(art: .artOrnamentFrost, value: model.tinsOut, title: "Tins out")
        }
    }

    @ViewBuilder
    private var taken: some View {
        VStack(spacing: 10) {
            SectionTitle(title: "What they took", detail: model.lines.isEmpty ? nil : "\(model.portions) portions")
            if model.lines.isEmpty {
                Text("Nothing yet. Hand a dish to start their list.")
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wraps()
            }
            ForEach(model.lines) { line in
                HStack(spacing: 12) {
                    PlateView(photo: line.photo, size: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line.dish)
                            .font(.copy(16, .bold))
                            .foregroundStyle(Color.cream)
                            .wraps()
                        Text(line.date.relativeDay)
                            .font(.copy(13))
                            .foregroundStyle(Color.creamDim)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    OrbButton(icon: .markMinus, size: 30, isFilled: false) { model.change(line, by: -1) }
                    Text("\(line.portions)")
                        .font(.display(20, .bold))
                        .foregroundStyle(Color.cream)
                        .contentTransition(.numericText(value: Double(line.portions)))
                        .frame(minWidth: 24)
                    OrbButton(icon: .markPlus, tint: .grape, size: 30) { model.change(line, by: 1) }
                    OrbButton(icon: .markTrash, tint: .berry, size: 30, isFilled: false) { model.remove(line) }
                }
                .padding(12)
                .glassCard(radius: 22)
            }
        }
    }

    @ViewBuilder
    private func tins(_ guest: Guest) -> some View {
        if !model.tins.isEmpty {
            VStack(spacing: 10) {
                SectionTitle(title: "Tins at \(guest.name)", detail: "\(model.tinsOut) out")
                ForEach(model.tins) { tin in
                    HStack(spacing: 12) {
                        Image(.artTin)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 46)
                            .opacity(tin.isBack ? 0.5 : 1)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tin.label)
                                .font(.copy(16, .bold))
                                .foregroundStyle(Color.cream)
                                .wraps()
                            Text(model.tinStatus(tin))
                                .font(.copy(13))
                                .foregroundStyle(tin.isOverdue ? Color.berry : (tin.isBack ? Color.spruce : Color.creamDim))
                                .wraps()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if tin.isBack {
                            Image(.sealHome)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 34, height: 34)
                        } else {
                            ChipButton(title: "Came back", icon: .markTinBack, isOn: true, tint: .frost) {
                                model.tinCameBack(tin)
                            }
                        }
                    }
                    .padding(12)
                    .glassCard(radius: 22)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        model.openTin(tin)
                    }
                }
            }
        }
    }
}
