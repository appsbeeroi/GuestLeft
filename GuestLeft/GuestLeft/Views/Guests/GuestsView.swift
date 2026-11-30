import SwiftUI

struct GuestsView: View {
    @State private var model = GuestsViewModel()

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 22) {
                    table
                    list
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 4)
                .padding(.bottom, Metric.tabClearance)
            }
            .scrollIndicators(.hidden)
        }
        .backdrop(.bgGuests)
        .fullScreenCover(item: $model.editor) { route in
            GuestEditorView(guestID: route.itemID)
        }
        .fullScreenCover(item: $model.detail) { route in
            GuestDetailView(guestID: route.id)
        }
        .notice($model.notice)
    }

    private var header: some View {
        ScreenHeader(title: "Who came", subtitle: model.subtitle) {
            OrbButton(icon: .markPlus, tint: .grape, size: 52) {
                model.add()
            }
        }
    }

    private var table: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                cloth
                    .padding(34)
                centerpiece
                ForEach(model.seats) { seat in
                    seatView(seat)
                        .position(model.position(of: seat, in: size))
                }
            }
        }
        .frame(height: 300)
        .animation(.bouncy, value: model.seats.count)
    }

    private var cloth: some View {
        Ellipse()
            .fill(RadialGradient(colors: [Color.candy.opacity(0.3), Color.grape.opacity(0.35), Color.plum.opacity(0.9)], center: .center, startRadius: 10, endRadius: 200))
            .overlay {
                Ellipse()
                    .strokeBorder(Color.gold.opacity(0.5), style: StrokeStyle(lineWidth: 1.2, dash: [5, 6]))
                    .padding(10)
            }
            .overlay {
                Ellipse()
                    .strokeBorder(Color.cream.opacity(0.18), lineWidth: 1)
            }
            .shadow(color: Color.grape.opacity(0.4), radius: 24, y: 10)
    }

    private var centerpiece: some View {
        VStack(spacing: 4) {
            Image(.artCandle)
                .resizable()
                .scaledToFit()
                .frame(height: 54)
            Text(model.night.title)
                .font(.display(18, .bold))
                .foregroundStyle(Color.cream)
                .multilineTextAlignment(.center)
                .wraps()
            Text(model.night.date.longDay)
                .font(.copy(12, .bold))
                .foregroundStyle(Color.creamDim)
                .multilineTextAlignment(.center)
                .wraps()
        }
        .frame(maxWidth: 170)
    }

    private func seatView(_ seat: GuestsViewModel.Seat) -> some View {
        Button {
            model.tap(seat)
        } label: {
            if let guest = seat.guest {
                ZStack {
                    Image(guest.ornament.art)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 46)
                    Text(guest.initial)
                        .font(.display(15, .bold))
                        .foregroundStyle(Color.cream)
                        .shadow(color: .nightDeep.opacity(0.6), radius: 2)
                        .offset(y: 5)
                }
            } else {
                Image(.markSeat)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color.muted)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.glass))
                    .overlay(Circle().strokeBorder(Color.line, style: StrokeStyle(lineWidth: 1, dash: [3, 3])))
            }
        }
        .buttonStyle(PressStyle(scale: 0.85))
    }

    @ViewBuilder
    private var list: some View {
        if model.guests.isEmpty {
            EmptyShelf(art: .artOrnamentGrape, title: "No guests yet", message: "Add the people who sat at the table and see what each of them took home.", actionTitle: "Add a guest") {
                model.add()
            }
        } else {
            VStack(spacing: 12) {
                SectionTitle(title: "Took home", detail: model.guestCount)
                ForEach(model.guests) { guest in
                    row(guest)
                }
            }
        }
    }

    private func row(_ guest: Guest) -> some View {
        Button {
            model.open(guest)
        } label: {
            HStack(spacing: 14) {
                Image(guest.ornament.art)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 54)
                VStack(alignment: .leading, spacing: 4) {
                    Text(guest.name)
                        .font(.display(19, .semibold))
                        .foregroundStyle(Color.cream)
                        .wraps()
                    if !guest.note.isEmpty {
                        Text(guest.note)
                            .font(.copy(13))
                            .foregroundStyle(Color.creamDim)
                            .wraps()
                    }
                    FlowLayout(spacing: 12, lineSpacing: 4) {
                        Tag(icon: .markHandoff, text: model.summary(of: guest), tint: .lilac)
                        if model.tinsOut(of: guest) > 0 {
                            Tag(icon: .markTinBack, text: model.tinsText(of: guest), tint: .frost)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(.markForward)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 13, height: 13)
                    .foregroundStyle(Color.muted)
            }
            .padding(14)
            .glassCard()
        }
        .buttonStyle(PressStyle(scale: 0.97))
    }
}
