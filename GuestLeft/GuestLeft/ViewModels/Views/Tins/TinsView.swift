import SwiftUI

struct TinsView: View {
    @State private var model = TinsViewModel()

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 24) {
                    if model.isEmpty {
                        EmptyShelf(art: .artTin, title: "The shelf is full", message: "When food leaves in your tin, put it here so it finds its way back.", actionTitle: "Add a tin") {
                            model.add()
                        }
                    } else {
                        counters
                        shelf(title: "Still out", tins: model.out, dim: false)
                        shelf(title: "Back on the shelf", tins: model.back, dim: true)
                    }
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 4)
                .padding(.bottom, Metric.tabClearance)
            }
            .scrollIndicators(.hidden)
        }
        .backdrop(.bgTins)
        .fullScreenCover(item: $model.editor) { route in
            TinEditorView(tinID: route.itemID)
        }
        .notice($model.notice)
    }

    private var header: some View {
        ScreenHeader(title: "Tins out", subtitle: model.subtitle) {
            OrbButton(icon: .markPlus, tint: .frost, size: 52) {
                model.add()
            }
        }
    }

    private var counters: some View {
        HStack(spacing: 8) {
            counter(value: model.out.count, title: "Out", icon: .markHandoff, tint: .frost)
            counter(value: model.back.count, title: "Home", icon: .markTinBack, tint: .spruce)
            counter(value: model.overdue, title: "Overdue", icon: .markHourglass, tint: .berry)
        }
    }

    private func counter(value: Int, title: String, icon: ImageResource, tint: Color) -> some View {
        VStack(spacing: 6) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundStyle(tint)
            Text("\(value)")
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .contentTransition(.numericText(value: Double(value)))
            Text(title)
                .font(.copy(12, .bold))
                .foregroundStyle(Color.creamDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassCard(radius: 22, glow: value > 0 && tint == .berry ? .berry : nil)
    }

    @ViewBuilder
    private func shelf(title: String, tins: [Tin], dim: Bool) -> some View {
        VStack(spacing: 12) {
            SectionTitle(title: title, detail: "\(tins.count)")
            if tins.isEmpty {
                Text(dim ? "No tin has come back yet." : "Every tin is home. Nice.")
                    .font(.copy(15))
                    .foregroundStyle(Color.creamDim)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wraps()
            } else {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(tins) { tin in
                        card(tin)
                            .opacity(dim ? 0.72 : 1)
                            .transition(.scale(scale: 0.85).combined(with: .opacity))
                    }
                }
                plank
            }
        }
        .animation(.bouncy, value: tins)
    }

    private var plank: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(LinearGradient(colors: [.goldSoft, .gold, .gold.opacity(0.6)], startPoint: .top, endPoint: .bottom))
            .frame(height: 8)
            .shadow(color: Color.gold.opacity(0.35), radius: 10, y: 4)
    }

    private func card(_ tin: Tin) -> some View {
        VStack(spacing: 10) {
            ZStack {
                Image(.artTin)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 96)
                if let photo = model.photo(of: tin) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(Color.cream, lineWidth: 2))
                        .offset(y: 6)
                }
            }
            Text(tin.label)
                .font(.display(16, .semibold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            HStack(spacing: 6) {
                if let art = model.ornament(of: tin) {
                    Image(art)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 20)
                }
                Text(model.holder(of: tin))
                    .font(.copy(13, .bold))
                    .foregroundStyle(Color.lilac)
                    .wraps()
            }
            Text(model.status(of: tin))
                .font(.copy(12, .bold))
                .foregroundStyle(model.statusTint(of: tin))
                .multilineTextAlignment(.center)
                .wraps()
            if !tin.isBack {
                ChipButton(title: "Came back", icon: .markTinBack, isOn: true, tint: .frost) {
                    model.cameBack(tin)
                }
            } else {
                Image(.sealHome)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .glassCard(glow: tin.isOverdue ? .berry : nil)
        .contentShape(Rectangle())
        .onTapGesture {
            model.open(tin)
        }
    }
}
