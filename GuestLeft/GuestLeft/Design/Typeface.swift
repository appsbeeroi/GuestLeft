import SwiftUI

enum Typeface {
    enum Display: String {
        case medium = "Fredoka-Medium"
        case semibold = "Fredoka-SemiBold"
        case bold = "Fredoka-Bold"
    }

    enum Copy: String {
        case regular = "Nunito-Regular"
        case semibold = "Nunito-SemiBold"
        case bold = "Nunito-Bold"
        case heavy = "Nunito-ExtraBold"
    }
}

extension Font {
    static func display(_ size: CGFloat, _ weight: Typeface.Display = .semibold) -> Font {
        .custom(weight.rawValue, size: size)
    }

    static func copy(_ size: CGFloat, _ weight: Typeface.Copy = .semibold) -> Font {
        .custom(weight.rawValue, size: size)
    }
}
