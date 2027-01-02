import BodyMetrics
import SwiftUI

enum Theme {
    static let background = dynamic(light: 0xF3F6FC, dark: 0x0A1128)
    static let card = dynamic(light: 0xFFFFFF, dark: 0x152042)
    static let primary = dynamic(light: 0x0B1533, dark: 0xF5F7FF)
    static let secondary = dynamic(
        light: 0x55607D, dark: 0xA9B4D0, highContrastLight: 0x343E5A, highContrastDark: 0xD5DCF0
    )
    /// The system red is too faint for text in light mode (3.6:1).
    static let destructive = dynamic(light: 0xC0262D, dark: 0xFF7A75)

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

    private static func dynamic(
        light: UInt32, dark: UInt32, highContrastLight: UInt32? = nil, highContrastDark: UInt32? = nil
    ) -> Color {
        Color(uiColor: UIColor { traits in
            let isHigh = traits.accessibilityContrast == .high
            let hex = traits.userInterfaceStyle == .dark
                ? (isHigh ? highContrastDark : nil) ?? dark
                : (isHigh ? highContrastLight : nil) ?? light
            return UIColor(Color(hex: hex))
        })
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
