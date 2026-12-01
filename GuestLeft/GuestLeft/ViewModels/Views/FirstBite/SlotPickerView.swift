import SwiftUI

struct SlotPickerView: View {
    let model: FirstBiteViewModel
    let slot: Int

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 10) {
                    if model.queue.isEmpty {
                        Text("Nothing is left at home to put on the plate.")
                            .font(.copy(15))
                            .foregroundStyle(Color.creamDim)
                            .wraps()
                    }
                    ForEach(model.queue) { dish in
                        row(dish)
                    }
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .background(Color.nightDeep)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Capsule()
                .fill(Color.gold)
                .frame(width: 6, height: 26)
            Text("Slice \(slot + 1)")
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .frame(maxWidth: .infinity, alignment: .leading)
            if model.slotDish(slot) != nil {
                ChipButton(title: "Empty it", icon: .markClose, isOn: false) {
                    model.clear(slot)
                }
            }
        }
        .padding(.horizontal, Metric.gutter)
        .padding(.top, 24)
        .padding(.bottom, 14)
    }

    private func row(_ dish: Dish) -> some View {
        Button {
            model.choose(dish, for: slot)
        } label: {
            HStack(spacing: 12) {
                PlateView(photo: model.photo(for: dish), size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(dish.name)
                        .font(.copy(16, .bold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    Text("\(dish.home) home · \(dish.daysLeftText)")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(.markPlus)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundStyle(Color.gold)
            }
            .padding(10)
            .glassCard(radius: 20)
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }
}
