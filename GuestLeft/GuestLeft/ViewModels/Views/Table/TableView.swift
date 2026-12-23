import SwiftUI

struct TableView: View {
    @State private var model = TableViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 18) {
                    filters
                    content
                    closedSection
                }
                .padding(.top, 4)
                .padding(.bottom, Metric.tabClearance)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .backdrop(.bgTable)
        .fullScreenCover(item: $model.editor) { route in
            DishEditorView(dishID: route.itemID)
        }
        .fullScreenCover(item: $model.detail) { route in
            DishDetailView(dishID: route.id)
        }
        .notice($model.notice)
    }

    private var header: some View {
        ScreenHeader(title: "Still home", subtitle: model.subtitle) {
            HStack(spacing: 10) {
                if !model.isTableEmpty {
                    ShareLink(item: model.passage, subject: Text("Still home")) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color.cream)
                            .frame(width: 52, height: 52)
                            .background(Circle().fill(Color.plumRaised))
                            .overlay(Circle().strokeBorder(Color.gold.opacity(0.35), lineWidth: 1))
                    }
                    .accessibilityLabel("Share what is still home")
                }
                OrbButton(icon: .markPlus, tint: .gold, size: 52) {
                    model.addDish()
                }
            }
        }
    }

    private var filters: some View {
        VStack(spacing: 12) {
            SearchField(text: $model.query, prompt: "Find a dish")
                .padding(.horizontal, Metric.gutter)
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(model.places, id: \.self) { option in
                        ChipButton(title: model.title(for: option), icon: option?.icon ?? .markSparkle, isOn: model.isSelected(option)) {
                            model.select(option)
                        }
                    }
                }
                .padding(.horizontal, Metric.gutter)
            }
            .scrollIndicators(.hidden)
        }
    }

    @ViewBuilder
    private var content: some View {
        if model.isTableEmpty {
            EmptyShelf(art: .artEmptyTable, title: "The table is clear", message: "Put down the first dish that stayed after the night.", actionTitle: "Put a dish down") {
                model.addDish()
            }
            .padding(.horizontal, Metric.gutter)
        } else if model.hasNoMatches {
            EmptyShelf(art: .artPlate, title: "No plate like that", message: "Try another name or another shelf.")
                .padding(.horizontal, Metric.gutter)
        } else {
            runner
        }
    }

    private var runner: some View {
        ZStack(alignment: .top) {
            cloth
            VStack(spacing: 14) {
                ForEach(Array(model.dishes.enumerated()), id: \.element.id) { index, dish in
                    card(dish, flipped: !index.isMultiple(of: 2))
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                }
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.vertical, 12)
        }
        .animation(.soft, value: model.dishes)
    }

    private var cloth: some View {
        RoundedRectangle(cornerRadius: 40, style: .continuous)
            .fill(LinearGradient(colors: [Color.candy.opacity(0.16), Color.grape.opacity(0.1)], startPoint: .top, endPoint: .bottom))
            .overlay {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .strokeBorder(Color.gold.opacity(0.35), style: StrokeStyle(lineWidth: 1.2, dash: [6, 6]))
                    .padding(6)
            }
            .frame(width: 150)
            .frame(maxHeight: .infinity)
    }

    private func card(_ dish: Dish, flipped: Bool) -> some View {
        HStack(spacing: 14) {
            if !flipped {
                plate(dish)
            }
            info(dish)
            if flipped {
                plate(dish)
            }
        }
        .padding(14)
        .glassCard(glow: model.isUrgent(dish) ? .berry : nil)
        .contentShape(Rectangle())
        .onTapGesture {
            model.open(dish)
        }
    }

    private func plate(_ dish: Dish) -> some View {
        ZStack(alignment: .bottomTrailing) {
            PlateView(photo: model.photo(for: dish), size: 92)
            if let seal = model.seal(for: dish) {
                Image(seal)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
                    .offset(x: 4, y: 4)
            }
        }
    }

    private func info(_ dish: Dish) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(dish.name)
                .font(.display(20, .semibold))
                .foregroundStyle(Color.cream)
                .wraps()
            FlowLayout(spacing: 10, lineSpacing: 4) {
                Tag(icon: dish.place.icon, text: dish.place.title)
                Tag(icon: .markSparkle, text: dish.course.title, tint: .muted)
            }
            PortionDots(home: dish.home, total: dish.cooked)
            HStack(spacing: 8) {
                Tag(icon: .markClock, text: dish.daysLeftText, tint: model.daysTint(dish))
                Spacer(minLength: 4)
                OrbButton(icon: .markMinus, tint: .candy, size: 34) {
                    model.eatOne(dish)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var closedSection: some View {
        if !model.closed.isEmpty {
            VStack(spacing: 12) {
                Button {
                    model.toggleClosed()
                } label: {
                    HStack {
                        SectionTitle(title: "Closed dishes", detail: "\(model.closed.count)")
                        Image(.markForward)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 13, height: 13)
                            .foregroundStyle(Color.muted)
                            .rotationEffect(.degrees(model.showClosed ? 90 : 0))
                    }
                }
                .buttonStyle(PressStyle(scale: 0.98))
                if model.showClosed {
                    ForEach(model.closed) { dish in
                        closedRow(dish)
                            .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, Metric.gutter)
            .padding(.top, 6)
        }
    }

    private func closedRow(_ dish: Dish) -> some View {
        HStack(spacing: 12) {
            Image(dish.state.seal)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(dish.name)
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .wraps()
                Text("\(dish.state.title) · \(dish.closedOn?.relativeDay ?? "")")
                    .font(.copy(13))
                    .foregroundStyle(Color.creamDim)
                    .wraps()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .glassCard(radius: 20)
        .contentShape(Rectangle())
        .onTapGesture {
            model.open(dish)
        }
    }
}
