import BodyMetrics
import SwiftUI

enum Theme {
    static let background = dynamic(light: 0xFFFFFF, dark: 0x0A1128)
    static let card = dynamic(light: 0xF3F6FC, dark: 0x152042)
    static let primary = dynamic(light: 0x0B1533, dark: 0xF5F7FF)
    static let secondary = dynamic(light: 0x55607D, dark: 0xA9B4D0)

    /// Identifies a category. Never used as a text color.
    static func color(for category: BMICategory) -> Color {
        switch category {
        case .jassoUnderweight: Color(hex: 0x19A7F2)
        case .whoSevereThinness: Color(hex: 0x4B5CF0)
        case .whoModerateThinness: Color(hex: 0x258BF5)
        case .whoMildThinness: Color(hex: 0x18C4E8)
        case .jassoNormal, .whoNormal: Color(hex: 0x22C77A)
        case .jassoObese1, .whoOverweight: Color(hex: 0xFFD02E)
        case .jassoObese2, .whoObese1: Color(hex: 0xFF9A2E)
        case .jassoObese3, .whoObese2: Color(hex: 0xFF6B5E)
        case .jassoObese4, .whoObese3: Color(hex: 0xF0478F)
        }
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(Color(hex: dark)) : UIColor(Color(hex: light)) })
    }
}

extension Color {
    fileprivate init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
