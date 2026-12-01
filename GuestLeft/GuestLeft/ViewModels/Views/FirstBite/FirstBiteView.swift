import SwiftUI

struct FirstBiteView: View {
    @State private var model = FirstBiteViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 24) {
                    tickets
                    composer
                    plans
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 4)
                .padding(.bottom, Metric.tabClearance)
            }
            .scrollIndicators(.hidden)
        }
        .backdrop(.bgFirstBite)
        .sheet(item: $model.picking) { route in
            SlotPickerView(model: model, slot: route.id)
                .presentationDetents([.medium, .large])
                .presentationBackground(Color.nightDeep)
                .presentationCornerRadius(34)
                .presentationDragIndicator(.hidden)
        }
        .notice($model.notice)
    }

    private var header: some View {
        ScreenHeader(title: "Eat this first", subtitle: model.subtitle) {
            Image(.sealToday)
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .rotationEffect(.degrees(-10))
        }
    }

    @ViewBuilder
    private var tickets: some View {
        if model.queue.isEmpty {
            EmptyShelf(art: .artPlate, title: "Nothing to rescue", message: "Dishes with portions at home line up here, oldest date first.")
        } else {
            VStack(spacing: 14) {
                ForEach(Array(model.queue.enumerated()), id: \.element.id) { index, dish in
                    ticket(dish, place: index + 1)
                        .transition(.asymmetric(insertion: .scale(scale: 0.9).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
                }
            }
            .animation(.bouncy, value: model.queue)
        }
    }

    private func ticket(_ dish: Dish, place: Int) -> some View {
        HStack(spacing: 0) {
            stub(dish, place: place)
                .frame(width: 96)
            PerforationLine()
                .stroke(Color.cream.opacity(0.3), style: StrokeStyle(lineWidth: 1.4, dash: [4, 5]))
                .frame(width: 2)
                .padding(.vertical, 16)
            details(of: dish)
                .padding(14)
        }
        .background {
            TicketShape(notch: 12, corner: 24, stub: 97)
                .fill(LinearGradient(colors: [Color.plumRaised, Color.plum], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay {
                    TicketShape(notch: 12, corner: 24, stub: 97)
                        .stroke(model.stubTint(dish).opacity(0.55), lineWidth: 1.2)
                }
                .shadow(color: Color.nightDeep.opacity(0.6), radius: 16, y: 8)
        }
    }

    private func stub(_ dish: Dish, place: Int) -> some View {
        VStack(spacing: 4) {
            Text("#\(place)")
                .font(.copy(13, .heavy))
                .foregroundStyle(Color.muted)
            Text(model.stubTop(dish))
                .font(.display(40, .bold))
                .foregroundStyle(model.stubTint(dish))
            Text(model.stubBottom(dish))
                .font(.copy(12, .heavy))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
            Image(.markClock)
                .resizable()
                .scaledToFit()
                .frame(width: 14, height: 14)
                .foregroundStyle(model.stubTint(dish))
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
    }

    private func details(of dish: Dish) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(dish.name)
                        .font(.display(19, .semibold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Tag(icon: dish.place.icon, text: "\(dish.home) in the \(dish.place.title.lowercased())")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let seal = model.seal(for: dish) {
                    Image(seal)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 36, height: 36)
                }
            }
            FlowLayout(spacing: 6, lineSpacing: 6) {
                ForEach(Freshness.allCases) { value in
                    freshnessChip(dish, value)
                }
            }
            HStack(spacing: 8) {
                if model.canRaise(dish) {
                    ChipButton(title: "Move up", icon: .markGrip, isOn: false) {
                        model.raise(dish)
                    }
                }
                Spacer(minLength: 0)
                ChipButton(title: "Ate one", icon: .markMinus, isOn: true, tint: .candy) {
                    model.eatOne(dish)
                }
            }
        }
    }

    private func freshnessChip(_ dish: Dish, _ value: Freshness) -> some View {
        let isOn = dish.freshness == value
        return Button {
            model.setFreshness(dish, value)
        } label: {
            HStack(spacing: 4) {
                Image(model.icon(for: value))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 12, height: 12)
                Text(value.title)
                    .font(.copy(12, .heavy))
                    .wraps()
            }
            .foregroundStyle(isOn ? Color.nightDeep : model.tint(for: value))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(isOn ? model.tint(for: value) : model.tint(for: value).opacity(0.12)))
        }
        .buttonStyle(PressStyle(scale: 0.9))
    }

    private var composer: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(title: "Leftover plate", detail: model.dayTitle(model.planDay))
            Text("Build a meal from what is left. Tap a slice to fill it.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .wraps()
            plate
                .frame(maxWidth: .infinity)
            FlowLayout {
                ForEach(model.dayOptions, id: \.self) { day in
                    ChipButton(title: model.dayTitle(day), icon: .markCalendar, isOn: Calendar.current.isDate(day, inSameDayAs: model.planDay), tint: .gold) {
                        model.pickDay(day)
                    }
                }
            }
            CandyButton(title: "Plan this plate", icon: .markSparkle, kind: .gold) {
                model.savePlan()
            }
        }
        .padding(16)
        .glassCard(glow: .gold)
    }

    private var plate: some View {
        ZStack {
            Image(.artPlate)
                .resizable()
                .scaledToFit()
            ForEach(0..<3, id: \.self) { index in
                slice(index)
            }
        }
        .frame(width: 270, height: 270)
    }

    private func slice(_ index: Int) -> some View {
        let dish = model.slotDish(index)
        let angle = (-90.0 + 120.0 * Double(index) + 60.0) * Double.pi / 180
        return ZStack {
            PlateSlice(index: index, count: 3, gap: 6)
                .fill(dish == nil ? AnyShapeStyle(Color.lilac.opacity(0.14)) : AnyShapeStyle(LinearGradient(colors: [Color.candy.opacity(0.75), Color.grape.opacity(0.7)], startPoint: .top, endPoint: .bottom)))
                .overlay {
                    PlateSlice(index: index, count: 3, gap: 6)
                        .stroke(Color.cream.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: dish == nil ? [4, 4] : []))
                }
                .padding(46)
                .contentShape(PlateSlice(index: index, count: 3, gap: 6))
                .onTapGesture {
                    model.pick(index)
                }
            Group {
                if let dish {
                    Text(dish.name)
                        .font(.copy(12, .heavy))
                        .foregroundStyle(Color.cream)
                        .multilineTextAlignment(.center)
                        .frame(width: 74)
                        .wraps()
                } else {
                    Image(.markPlus)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 18, height: 18)
                        .foregroundStyle(Color.grape)
                }
            }
            .offset(x: CGFloat(cos(angle)) * 50, y: CGFloat(sin(angle)) * 50)
            .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var plans: some View {
        if !model.plans.isEmpty {
            VStack(spacing: 10) {
                SectionTitle(title: "Planned plates", detail: "\(model.plans.count)")
                ForEach(model.plans) { plan in
                    HStack(spacing: 12) {
                        Image(.artPlate)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 46, height: 46)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(plan.day.relativeDay)
                                .font(.copy(16, .bold))
                                .foregroundStyle(Color.gold)
                            Text(model.names(of: plan).joined(separator: ", "))
                                .font(.copy(14))
                                .foregroundStyle(Color.cream)
                                .wraps()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        OrbButton(icon: .markTrash, tint: .berry, size: 34, isFilled: false) {
                            model.deletePlan(plan)
                        }
                    }
                    .padding(12)
                    .glassCard(radius: 22)
                }
            }
        }
    }
}
