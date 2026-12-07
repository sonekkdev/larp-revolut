import SwiftUI

enum Brand {
    static let blue = Color(hex: 0x0666EB)
    static let black = Color(hex: 0x000000)
    static let green = Color(hex: 0x00A857)
    static let red = Color(hex: 0xE0353C)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

struct Palette {
    let scheme: ColorScheme

    var isDark: Bool { scheme == .dark }

    var bg: Color { isDark ? Color(hex: 0x000000) : Color(hex: 0xFFFFFF) }
    var elevated: Color { isDark ? Color(hex: 0x1B1B1D) : Color(hex: 0xFFFFFF) }
    var surface: Color { isDark ? Color(hex: 0x151517) : Color(hex: 0xF4F4F6) }
    var surface2: Color { isDark ? Color(hex: 0x242427) : Color(hex: 0xECECEF) }
    var text: Color { isDark ? Color(hex: 0xFFFFFF) : Color(hex: 0x0B0B0C) }
    var text2: Color { isDark ? Color(hex: 0x9B9BA1) : Color(hex: 0x6E6E73) }
    var text3: Color { isDark ? Color(hex: 0x6B6B71) : Color(hex: 0x9A9AA0) }
    var sep: Color { isDark ? Color(hex: 0x26262A) : Color(hex: 0xEFEFF2) }
    var inverse: Color { isDark ? Color(hex: 0x000000) : Color(hex: 0xFFFFFF) }
    var green: Color { isDark ? Color(hex: 0x2BD67B) : Brand.green }
    var red: Color { isDark ? Color(hex: 0xFF5C5C) : Brand.red }
}

enum Typo {
    static func display(_ size: CGFloat) -> Font {
        .custom("AeonikProRevolut-Black", size: size)
    }

    static func headline(_ size: CGFloat) -> Font {
        .custom("AeonikProRevolut-Medium", size: size)
    }

    static func label(_ size: CGFloat) -> Font {
        .custom("Inter-Medium", size: size)
    }

    static func body(_ size: CGFloat) -> Font {
        .custom("Inter-Regular", size: size)
    }

    static func bold(_ size: CGFloat) -> Font {
        .custom("Inter-Bold", size: size)
    }
}

func flagEmoji(for currency: String) -> String {
    switch currency {
    case "GBP": return "🇬🇧"
    case "USD": return "🇺🇸"
    case "EUR": return "🇪🇺"
    case "PLN": return "🇵🇱"
    default: return "🏦"
    }
}

func relativeDayLabel(_ date: Date) -> String {
    let calendar = Calendar.current
    if calendar.isDateInToday(date) { return "Dzisiaj" }
    if calendar.isDateInYesterday(date) { return "Wczoraj" }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "pl_PL")
    formatter.dateFormat = "d MMM"
    return formatter.string(from: date)
}
