import SwiftUI

struct FieldBox: View {
    let title: String
    let prompt: String
    @Binding var text: String
    var isMultiline = false

    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.copy(12, .heavy))
                .kerning(1.2)
                .foregroundStyle(Color.muted)
            field
                .font(.copy(17, .semibold))
                .foregroundStyle(Color.cream)
                .tint(Color.candy)
                .focused($isFocused)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.glass)
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(isFocused ? Color.candy.opacity(0.8) : Color.line, lineWidth: isFocused ? 1.5 : 1)
                        }
                }
                .animation(.soft, value: isFocused)
        }
    }

    @ViewBuilder
    private var field: some View {
        if isMultiline {
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color.muted), axis: .vertical)
        } else {
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color.muted))
        }
    }
}

struct CountStepper: View {
    let title: String
    var caption: String?
    @Binding var value: Int
    let range: ClosedRange<Int>
    var tint: Color = .candy
    var onLimit: (() -> Void)?

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.copy(16, .bold))
                    .foregroundStyle(Color.cream)
                    .wraps()
                if let caption {
                    Text(caption)
                        .font(.copy(13))
                        .foregroundStyle(Color.creamDim)
                        .wraps()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            step(.markMinus, delta: -1)
            Text("\(value)")
                .font(.display(24, .bold))
                .foregroundStyle(Color.cream)
                .contentTransition(.numericText(value: Double(value)))
                .frame(minWidth: 34)
            step(.markPlus, delta: 1)
        }
        .padding(14)
        .glassCard(radius: 22)
    }

    private func step(_ icon: ImageResource, delta: Int) -> some View {
        let next = value + delta
        let allowed = range.contains(next)
        return Button {
            if allowed {
                withAnimation(.soft) { value = next }
                SoundPlayer.shared.play(.tap)
            } else {
                onLimit?()
            }
        } label: {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .foregroundStyle(allowed ? Color.cream : Color.muted)
                .frame(width: 40, height: 40)
                .background(Circle().fill(allowed ? tint.opacity(0.3) : Color.glass))
                .overlay(Circle().strokeBorder(Color.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle(scale: 0.85))
    }
}

struct DayStrip: View {
    @Binding var selection: Date
    var start: Date = Date().startOfDay.adding(days: -3)
    var count = 24
    var tint: Color = .candy

    private var days: [Date] {
        (0..<count).map { start.adding(days: $0) }
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(days, id: \.self) { day in
                        cell(day)
                            .id(day)
                    }
                }
                .padding(.horizontal, Metric.gutter)
                .padding(.vertical, 4)
            }
            .scrollIndicators(.hidden)
            .onAppear {
                DispatchQueue.main.async {
                    proxy.scrollTo(selection.startOfDay, anchor: .center)
                }
            }
        }
    }

    private func cell(_ day: Date) -> some View {
        let isOn = Calendar.current.isDate(day, inSameDayAs: selection)
        let isToday = Calendar.current.isDateInToday(day)
        return Button {
            withAnimation(.soft) { selection = day }
            SoundPlayer.shared.play(.tap)
        } label: {
            VStack(spacing: 4) {
                Text(day.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .font(.copy(11, .heavy))
                    .foregroundStyle(isOn ? Color.cream.opacity(0.85) : Color.muted)
                Text(day.formatted(.dateTime.day()))
                    .font(.display(22, .bold))
                    .foregroundStyle(isOn ? Color.cream : Color.creamDim)
                Text(day.formatted(.dateTime.month(.abbreviated)))
                    .font(.copy(11, .bold))
                    .foregroundStyle(isOn ? Color.cream.opacity(0.85) : Color.muted)
                Circle()
                    .fill(isToday ? Color.gold : .clear)
                    .frame(width: 5, height: 5)
            }
            .padding(.vertical, 10)
            .frame(width: 58)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [tint, tint.opacity(0.7)], startPoint: .top, endPoint: .bottom)) : AnyShapeStyle(Color.glass))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(isOn ? Color.cream.opacity(0.35) : Color.line, lineWidth: 1)
                    }
            }
        }
        .buttonStyle(PressStyle(scale: 0.92))
    }
}

struct OrnamentToggle: View {
    @Binding var isOn: Bool
    var tint: Color = .candy

    var body: some View {
        Button {
            withAnimation(.bouncy) { isOn.toggle() }
            SoundPlayer.shared.play(.toggle)
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(isOn ? AnyShapeStyle(LinearGradient(colors: [tint.opacity(0.9), tint.opacity(0.55)], startPoint: .leading, endPoint: .trailing)) : AnyShapeStyle(Color.glass))
                    .overlay(Capsule(style: .continuous).strokeBorder(Color.line, lineWidth: 1))
                    .frame(width: 58, height: 34)
                knob
                    .padding(3)
            }
        }
        .buttonStyle(PressStyle(scale: 0.92))
    }

    private var knob: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: isOn ? [.goldSoft, .gold] : [.creamDim, .muted], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: 18))
            Circle()
                .fill(Color.white.opacity(0.7))
                .frame(width: 6, height: 6)
                .offset(x: -5, y: -5)
        }
        .frame(width: 28, height: 28)
        .shadow(color: isOn ? Color.gold.opacity(0.6) : .clear, radius: 6)
    }
}

struct SearchField: View {
    @Binding var text: String
    let prompt: String

    var body: some View {
        HStack(spacing: 10) {
            Image(.markSearch)
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .foregroundStyle(Color.muted)
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(Color.muted))
                .font(.copy(16, .semibold))
                .foregroundStyle(Color.cream)
                .tint(Color.candy)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(.markClose)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundStyle(Color.creamDim)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.glass))
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            Capsule(style: .continuous)
                .fill(Color.glass)
                .overlay(Capsule(style: .continuous).strokeBorder(Color.line, lineWidth: 1))
        }
    }
}
