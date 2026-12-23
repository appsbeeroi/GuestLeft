import SwiftUI
import StoreKit

struct SideboardView: View {
    @State private var model = SideboardViewModel()
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(spacing: 18) {
                    garland
                    stats
                    seasonCard
                    cabinet
                    rateRow
                    footnote
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.top, 4)
                .padding(.bottom, Metric.tabClearance)
            }
            .scrollIndicators(.hidden)
        }
        .backdrop(.bgSideboard)
        .fullScreenCover(isPresented: $model.showPrivacy) {
            PrivacyView()
        }
        .notice($model.notice)
    }

    private var header: some View {
        ScreenHeader(title: "Sideboard", subtitle: model.subtitle) {
            Image(.artCandle)
                .resizable()
                .scaledToFit()
                .frame(height: 56)
        }
    }

    private var garland: some View {
        Image(.artGarland)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .padding(.horizontal, -8)
    }

    private var stats: some View {
        HStack(spacing: 8) {
            ForEach(model.stats, id: \.title) { item in
                StatTile(art: item.art, value: item.value, title: item.title)
            }
        }
    }

    private var seasonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(.artOrnamentGold)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 34, height: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("This season")
                        .font(.display(20, .semibold))
                        .foregroundStyle(Color.cream)
                    Text(model.seasonLine)
                        .font(.copy(13, .semibold))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(Int((model.seasonProgress * 100).rounded()))%")
                    .font(.display(22, .bold))
                    .foregroundStyle(Color.gold)
                    .contentTransition(.numericText())
            }
            GeometryReader { proxy in
                Capsule()
                    .fill(Color.glass)
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(LinearGradient(colors: [.goldSoft, .gold, .candy], startPoint: .leading, endPoint: .trailing))
                            .frame(width: max(proxy.size.width * model.seasonProgress, 6))
                            .shadow(color: Color.gold.opacity(0.5), radius: 6)
                    }
            }
            .frame(height: 8)
            .animation(.soft, value: model.seasonProgress)
            if !model.recentShares.isEmpty {
                HStack(spacing: 6) {
                    Image(.markHandoff)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 13, height: 13)
                        .foregroundStyle(Color.muted)
                    Text(model.recentShares.joined(separator: " · "))
                        .font(.copy(12, .bold))
                        .foregroundStyle(Color.muted)
                        .lineLimit(1)
                }
            }
        }
        .padding(16)
        .glassCard(radius: Metric.radius, glow: .gold)
    }

    private var rateRow: some View {
        RowButton(icon: .markSparkle, title: "Rate GuestLeft", detail: "Tell others how the night went", tint: .candy) {
            SoundPlayer.shared.play(.tap)
            requestReview()
        }
    }

    private var cabinet: some View {
        VStack(spacing: 10) {
            ForEach(SideboardViewModel.Drawer.allCases) { drawer in
                drawerView(drawer)
            }
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: Metric.radius + 8, style: .continuous)
                .fill(LinearGradient(colors: [Color.plumRaised.opacity(0.9), Color.nightDeep.opacity(0.9)], startPoint: .top, endPoint: .bottom))
                .overlay {
                    RoundedRectangle(cornerRadius: Metric.radius + 8, style: .continuous)
                        .strokeBorder(Color.gold.opacity(0.35), lineWidth: 1.2)
                }
        }
    }

    private func drawerView(_ drawer: SideboardViewModel.Drawer) -> some View {
        let isOpen = model.open == drawer
        return VStack(spacing: 0) {
            Button {
                model.toggle(drawer)
            } label: {
                HStack(spacing: 12) {
                    Image(drawer.icon)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(drawer.tint)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(drawer.tint.opacity(0.16)))
                    Text(drawer.title)
                        .font(.display(18, .semibold))
                        .foregroundStyle(Color.cream)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .wraps()
                    Capsule()
                        .fill(LinearGradient(colors: [.goldSoft, .gold], startPoint: .top, endPoint: .bottom))
                        .frame(width: 30, height: 7)
                        .rotationEffect(.degrees(isOpen ? 90 : 0))
                }
                .padding(14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle(scale: 0.98))
            if isOpen {
                content(drawer)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 16)
                    .transition(.asymmetric(insertion: .move(edge: .top).combined(with: .opacity), removal: .opacity))
            }
        }
        .background {
            RoundedRectangle(cornerRadius: Metric.radius, style: .continuous)
                .fill(Color.plum)
                .shadow(color: Color.nightDeep.opacity(isOpen ? 0.7 : 0.3), radius: isOpen ? 18 : 6, y: isOpen ? 10 : 3)
        }
        .overlay {
            RoundedRectangle(cornerRadius: Metric.radius, style: .continuous)
                .strokeBorder(isOpen ? drawer.tint.opacity(0.5) : Color.line, lineWidth: 1)
        }
        .clipShape(RoundedRectangle(cornerRadius: Metric.radius, style: .continuous))
        .scaleEffect(isOpen ? 1 : 0.985)
    }

    @ViewBuilder
    private func content(_ drawer: SideboardViewModel.Drawer) -> some View {
        switch drawer {
        case .night: nightDrawer
        case .sounds: soundsDrawer
        case .reminder: reminderDrawer
        case .privacy: privacyDrawer
        case .shelf: shelfDrawer
        }
    }

    private var nightDrawer: some View {
        VStack(spacing: 14) {
            FieldBox(title: "Name of the night", prompt: "New Year's Eve", text: $model.title)
            FieldBox(title: "Host", prompt: "Your name", text: $model.host)
            VStack(alignment: .leading, spacing: 8) {
                Text("DATE")
                    .font(.copy(12, .heavy))
                    .kerning(1.2)
                    .foregroundStyle(Color.muted)
                DayStrip(selection: $model.date, start: model.stripStart, count: 120, tint: .gold)
                    .padding(.horizontal, -14)
            }
            CountStepper(title: "Seats at the table", value: $model.seats, range: 1...16, tint: .gold)
            if model.isDirty {
                CandyButton(title: "Save the night", icon: .markCheck, kind: .gold) {
                    model.saveNight()
                }
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            HStack(spacing: 12) {
                Image(model.isClosed ? .sealCleared : .artCloche)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(model.isClosed ? "The night is closed" : "The night is open")
                        .font(.copy(16, .bold))
                        .foregroundStyle(Color.cream)
                    Text(model.isClosed ? "Only eating and handing out now." : "You can still add portions.")
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                ChipButton(title: model.isClosed ? "Reopen" : "Close", isOn: !model.isClosed, tint: .gold) {
                    model.toggleClosed()
                }
            }
            .padding(12)
            .glassCard(radius: 20)
        }
        .animation(.soft, value: model.isDirty)
    }

    private var soundsDrawer: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Text("All sounds")
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
                OrnamentToggle(isOn: $model.soundsOn, tint: .candy)
            }
            if model.soundsOn {
                VStack(spacing: 6) {
                    ForEach(Sound.allCases) { sound in
                        soundRow(sound)
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.soft, value: model.soundsOn)
    }

    private func soundRow(_ sound: Sound) -> some View {
        let isOn = model.isOn(sound)
        return HStack(spacing: 10) {
            OrbButton(icon: .markSound, tint: .candy, size: 34, isFilled: false) {
                model.listen(sound)
            }
            Text(sound.title)
                .font(.copy(15, .semibold))
                .foregroundStyle(isOn ? Color.cream : Color.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
                .wraps()
            Button {
                model.toggleSound(sound)
            } label: {
                Image(isOn ? .markCheck : .markClose)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 12, height: 12)
                    .foregroundStyle(isOn ? Color.nightDeep : Color.muted)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(isOn ? Color.candy : Color.glass))
            }
            .buttonStyle(PressStyle(scale: 0.85))
        }
        .padding(.vertical, 4)
    }

    private var reminderDrawer: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text("Remind me a day before food runs out, and on the day a tin is due back")
                    .font(.copy(15, .bold))
                    .foregroundStyle(Color.cream)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .wraps()
                OrnamentToggle(isOn: $model.reminderOn, tint: .frost)
            }
            if model.reminderOn {
                Text("At what time")
                    .font(.copy(14, .bold))
                    .foregroundStyle(Color.creamDim)
                FlowLayout {
                    ForEach(model.hours, id: \.self) { hour in
                        ChipButton(title: model.hourTitle(hour), icon: .markClock, isOn: model.settings.reminderHour == hour, tint: .frost) {
                            model.setHour(hour)
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.soft, value: model.reminderOn)
    }

    private var privacyDrawer: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Everything you add stays on this phone. Nothing is sent anywhere.")
                .font(.copy(14))
                .foregroundStyle(Color.creamDim)
                .wraps()
            RowButton(icon: .markShield, title: "Privacy Policy", detail: "Read how GuestLeft treats your data", tint: .spruce) {
                model.openPrivacy()
            }
        }
    }

    private var shelfDrawer: some View {
        VStack(spacing: 10) {
            if model.hasSample {
                CandyButton(title: "Remove the example night", icon: .markClose, kind: .glass) {
                    model.removeSample()
                }
            }
            CandyButton(title: "Clear everything", icon: .markTrash, kind: .danger) {
                model.clearEverything()
            }
        }
    }

    private var footnote: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(.markSnow)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                Text(model.footerNote)
                    .font(.copy(13, .semibold))
                    .multilineTextAlignment(.center)
                    .wraps()
                Image(.markSnow)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
            }
            Text(model.versionText)
                .font(.copy(12, .bold))
                .foregroundStyle(Color.muted.opacity(0.7))
        }
        .foregroundStyle(Color.muted)
        .frame(maxWidth: .infinity)
    }
}
