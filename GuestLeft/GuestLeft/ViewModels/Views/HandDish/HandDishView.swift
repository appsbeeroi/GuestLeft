import SwiftUI

struct HandDishView: View {
    @State private var model: HandDishViewModel
    @Environment(\.dismiss) private var dismiss

    init(mode: HandMode) {
        _model = State(initialValue: HandDishViewModel(mode: mode))
    }

    var body: some View {
        EditorShell(title: "Hand a dish", backdrop: .bgGuests, onClose: { dismiss() }) {
            summary
            if model.isFromDish {
                guestPicker
            } else {
                dishPicker
            }
            CountStepper(title: "Portions", caption: model.caption, value: $model.portions, range: model.portionRange, tint: .grape, onLimit: model.limitReached)
            dateBlock
            tinBlock
        } footer: {
            CandyButton(title: "Hand it over", icon: .markHandoff, kind: .candy) {
                model.confirm()
            }
        }
        .notice($model.notice)
        .onChange(of: model.didFinish) { _, done in
            if done { dismiss() }
        }
    }

    private var summary: some View {
        HStack(spacing: 14) {
            if model.isFromDish, let dish = model.dish {
                PlateView(photo: model.photo(for: dish), size: 70)
            } else if let guest = model.guest {
                Image(guest.ornament.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 66)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(model.headline)
                    .font(.display(22, .bold))
                    .foregroundStyle(Color.cream)
                    .wraps()
                Text(model.caption)
                    .font(.copy(14))
                    .foregroundStyle(Color.creamDim)
                    .wraps()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(.sealSent)
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
        }
        .padding(14)
        .glassCard(glow: .grape)
    }

    private var guestPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Who takes it")
            FlowLayout(spacing: 10, lineSpacing: 10) {
                ForEach(model.guests) { guest in
                    guestChip(guest)
                }
            }
            HStack(spacing: 10) {
                FieldBox(title: "New guest", prompt: "Name", text: $model.newGuest)
                OrbButton(icon: .markPlus, tint: .grape, size: 50) {
                    model.addGuest()
                }
                .padding(.top, 22)
            }
        }
    }

    private func guestChip(_ guest: Guest) -> some View {
        let isOn = model.guestID == guest.id
        return Button {
            model.pickGuest(guest)
        } label: {
            HStack(spacing: 8) {
                Image(guest.ornament.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 30)
                Text(guest.name)
                    .font(.copy(15, .bold))
                    .foregroundStyle(isOn ? Color.cream : Color.creamDim)
                    .wraps()
            }
            .padding(.leading, 8)
            .padding(.trailing, 14)
            .padding(.vertical, 6)
            .background {
                Capsule(style: .continuous)
                    .fill(isOn ? Color.grape.opacity(0.55) : Color.glass)
                    .overlay(Capsule(style: .continuous).strokeBorder(isOn ? Color.lilac : Color.line, lineWidth: 1))
            }
        }
        .buttonStyle(PressStyle(scale: 0.93))
    }

    @ViewBuilder
    private var dishPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Which dish")
            if model.dishes.isEmpty {
                Text("Nothing is left at home to hand over.")
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .wraps()
            }
            ForEach(model.dishes) { dish in
                dishRow(dish)
            }
        }
    }

    private func dishRow(_ dish: Dish) -> some View {
        let isOn = model.dishID == dish.id
        return Button {
            model.pickDish(dish)
        } label: {
            HStack(spacing: 12) {
                PlateView(photo: model.photo(for: dish), size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(dish.name)
                        .font(.copy(16, .bold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Text("\(dish.home) home · \(dish.place.title)")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(.markCheck)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.cream)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(isOn ? Color.grape : Color.glass))
                    .opacity(isOn ? 1 : 0.5)
            }
            .padding(10)
            .glassCard(radius: 20, glow: isOn ? .lilac : nil)
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }

    private var dateBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "Handed over", detail: model.date.relativeDay)
            DayStrip(selection: $model.date, start: Date().startOfDay.adding(days: -14), count: 18, tint: .grape)
                .padding(.horizontal, -Metric.gutter)
        }
    }

    private var tinBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(.artTin)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text("It went in a tin")
                        .font(.copy(16, .bold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Text("Adds the tin to the Tins shelf")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                OrnamentToggle(isOn: $model.inTin, tint: .frost)
            }
            .padding(14)
            .glassCard(radius: 22)
            if model.inTin {
                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(title: "Bring it back by", detail: model.returnBy.shortDay)
                    DayStrip(selection: $model.returnBy, start: Date().startOfDay, count: 30, tint: .frost)
                        .padding(.horizontal, -Metric.gutter)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.soft, value: model.inTin)
    }
}
