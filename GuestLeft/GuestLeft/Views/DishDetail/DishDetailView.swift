import SwiftUI

struct DishDetailView: View {
    @State private var model: DishDetailViewModel
    @Environment(\.dismiss) private var dismiss

    init(dishID: UUID) {
        _model = State(initialValue: DishDetailViewModel(dishID: dishID))
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let dish = model.dish {
                ScrollView {
                    VStack(spacing: 22) {
                        hero(dish)
                        titleBlock(dish)
                        stats(dish)
                        if dish.isOpen {
                            actions
                            freshness(dish)
                        } else {
                            closedBanner(dish)
                        }
                        handoffs
                        tins
                        CandyButton(title: "Delete dish", icon: .markTrash, kind: .glass) {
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
        .backdrop(.bgTable)
        .fullScreenCover(item: $model.editor) { route in
            DishEditorView(dishID: route.itemID)
        }
        .fullScreenCover(item: $model.handing) { route in
            HandDishView(mode: route.mode)
        }
        .notice($model.notice)
        .onChange(of: model.shouldClose) { _, close in
            if close { dismiss() }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            OrbButton(icon: .markClose, size: 42, isFilled: false) {
                dismiss()
            }
            Text("On the plate")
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

    private func hero(_ dish: Dish) -> some View {
        VStack(spacing: 14) {
            ZStack {
                ring
                PlateView(photo: model.photo, size: 200)
            }
            .frame(width: 270, height: 270)
            if dish.isOpen, dish.home > 0 {
                Button {
                    model.eatOne()
                } label: {
                    HStack(spacing: 8) {
                        Image(.markMinus)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 14, height: 14)
                        Text("Eat one portion")
                            .font(.copy(15, .heavy))
                    }
                    .foregroundStyle(Color.cream)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.candy.opacity(0.3)))
                    .overlay(Capsule().strokeBorder(Color.candy.opacity(0.6), lineWidth: 1))
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    private var ring: some View {
        let dots = model.dots
        return ZStack {
            ForEach(Array(dots.enumerated()), id: \.offset) { index, dot in
                Circle()
                    .fill(dot.color)
                    .overlay(Circle().strokeBorder(Color.cream.opacity(0.35), lineWidth: 1))
                    .frame(width: 13, height: 13)
                    .shadow(color: dot.color.opacity(0.6), radius: 4)
                    .offset(y: -122)
                    .rotationEffect(.degrees(Double(index) / Double(max(dots.count, 1)) * 360))
            }
        }
        .animation(.bouncy, value: dots.count)
    }

    private func titleBlock(_ dish: Dish) -> some View {
        VStack(spacing: 10) {
            Text(dish.name)
                .font(.display(32, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            FlowLayout(spacing: 14, lineSpacing: 6) {
                Tag(icon: dish.place.icon, text: dish.place.title)
                Tag(icon: .markSparkle, text: dish.course.title)
                Tag(icon: .markCalendar, text: "Until \(dish.keepUntil.shortDay)")
                Tag(icon: .markClock, text: dish.daysLeftText, tint: model.daysTint)
            }
            if !dish.note.isEmpty {
                Text(dish.note)
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .multilineTextAlignment(.center)
                    .wraps()
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func stats(_ dish: Dish) -> some View {
        HStack(spacing: 8) {
            StatTile(art: .artOrnamentCandy, value: dish.home, title: "Home")
            StatTile(art: .artOrnamentGrape, value: model.sent, title: "Sent")
            StatTile(art: .artOrnamentGold, value: dish.eaten, title: "Eaten")
            StatTile(art: .artOrnamentFrost, value: dish.cleared, title: "Cleared")
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            SectionTitle(title: "Close it out")
            HStack(spacing: 8) {
                SealButton(seal: .sealAte, title: "Ate it") { model.closeAsEaten() }
                SealButton(seal: .sealSent, title: "Hand to guest") { model.hand() }
                SealButton(seal: .sealCleared, title: "Clear away") { model.clearAway() }
            }
            .padding(.vertical, 14)
            .glassCard()
        }
    }

    private func freshness(_ dish: Dish) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "How does it look")
            FlowLayout {
                ForEach(Freshness.allCases) { value in
                    ChipButton(title: value.title, icon: model.freshnessIcon(value), isOn: dish.freshness == value, tint: model.freshnessTint(value)) {
                        model.setFreshness(value)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func closedBanner(_ dish: Dish) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                Image(dish.state.seal)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 58, height: 58)
                VStack(alignment: .leading, spacing: 4) {
                    Text(dish.state.title)
                        .font(.display(20, .semibold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Text(dish.closedOn.map { "Closed \($0.relativeDay.lowercased())" } ?? "Closed")
                        .font(.copy(14))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            CandyButton(title: "Put back on the table", icon: .markPlus, kind: .glass) {
                model.reopen()
            }
        }
        .padding(16)
        .glassCard()
    }

    @ViewBuilder
    private var handoffs: some View {
        if !model.lines.isEmpty {
            VStack(spacing: 10) {
                SectionTitle(title: "Left with guests", detail: model.sentText)
                ForEach(model.lines) { line in
                    handoffRow(line)
                }
            }
        }
    }

    private func handoffRow(_ line: DishDetailViewModel.Line) -> some View {
        HStack(spacing: 12) {
            Image(line.ornament.art)
                .resizable()
                .scaledToFit()
                .frame(height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(line.guest)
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

    @ViewBuilder
    private var tins: some View {
        if !model.tins.isEmpty {
            VStack(spacing: 10) {
                SectionTitle(title: "Tins with this dish", detail: "\(model.tins.count)")
                ForEach(model.tins) { tin in
                    HStack(spacing: 12) {
                        Image(.artTin)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tin.label)
                                .font(.copy(16, .bold))
                                .foregroundStyle(Color.cream)
                                .wraps()
                            Text(tin.isBack ? "Back on the shelf" : model.holder(of: tin))
                                .font(.copy(13))
                                .foregroundStyle(tin.isBack ? Color.spruce : Color.creamDim)
                                .wraps()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        if tin.isBack {
                            Image(.sealHome)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 30, height: 30)
                        }
                    }
                    .padding(12)
                    .glassCard(radius: 22)
                }
            }
        }
    }
}
