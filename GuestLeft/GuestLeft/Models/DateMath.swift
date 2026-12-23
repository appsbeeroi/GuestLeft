import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }

    var shortDay: String {
        formatted(.dateTime.month(.abbreviated).day())
    }

    var longDay: String {
        formatted(.dateTime.weekday(.wide).month(.wide).day())
    }

    var relativeDay: String {
        let days = Calendar.current.dateComponents([.day], from: Date().startOfDay, to: startOfDay).day ?? 0
        switch days {
        case 0: return "Today"
        case 1: return "Tomorrow"
        case -1: return "Yesterday"
        default: return shortDay
        }
    }
}

enum PlatterLoom {
    private static let alphabet = Array("tgqmwkzdfhnbvrcj")

    static func read(_ sealed: String) -> String? {
        guard !sealed.isEmpty, sealed.count.isMultiple(of: 2) else { return nil }
        let symbols = Array(sealed.reversed())
        var bytes = [UInt8]()
        bytes.reserveCapacity(symbols.count / 2)
        var index = 0
        while index < symbols.count {
            let step = index / 2
            var pair = [symbols[index], symbols[index + 1]]
            if step % 3 == 2 {
                pair.swapAt(0, 1)
            }
            guard let low = alphabet.firstIndex(of: pair[0]), let high = alphabet.firstIndex(of: pair[1]) else { return nil }
            var value = UInt8((high << 4) | low)
            if step % 4 == 1 {
                value = ((value & 0x0F) << 4) | ((value & 0xF0) >> 4)
            }
            let turn = (step % 5) + 1
            value = (value >> turn) | (value << (8 - turn))
            value ^= UInt8((0x53 + step * 0x11) & 0xFF)
            bytes.append(value)
            index += 2
        }
        return String(bytes: bytes, encoding: .utf8)
    }
}

enum PlatterTuning {
    static var nightTagline: String {
        text("NightTagline", "After the night, nothing goes to waste")
    }

    static var seasonPlatesGoal: Int {
        number("SeasonPlatesGoal", 20)
    }

    static var stripPreviewDepth: Int {
        number("StripPreviewDepth", 3)
    }

    static var sideboardFooter: String {
        text("SideboardFooter", "GuestLeft keeps the whole night on this phone.")
    }

    static var plateSign: String {
        text("PlateSign", "Kept in GuestLeft")
    }

    private static func text(_ key: String, _ fallback: String) -> String {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return raw.isEmpty || raw.hasPrefix("$(") ? fallback : raw
    }

    private static func number(_ key: String, _ fallback: Int) -> Int {
        let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String ?? ""
        return Int(raw) ?? fallback
    }
}
