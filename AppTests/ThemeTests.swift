import SwiftUI
import Testing
import UIKit

@testable import Irohakari

/// WCAG AA for body text. Xcode's audit also reports text blurred behind the navigation bar,
/// so the palette itself is checked here.
@MainActor
@Suite struct ThemeTests {
    @Test(arguments: [UIUserInterfaceStyle.light, .dark], [UIAccessibilityContrast.normal, .high])
    func textIsReadable(style: UIUserInterfaceStyle, contrast: UIAccessibilityContrast) throws {
        let traits = UITraitCollection {
            $0.userInterfaceStyle = style
            $0.accessibilityContrast = contrast
        }
        let surfaces = [
            UIColor(Theme.background), UIColor(Theme.card), .systemGroupedBackground, .secondarySystemGroupedBackground,
        ]
        let texts = [
            UIColor(Theme.primary), UIColor(Theme.secondary), UIColor(Theme.destructive),
            try #require(UIColor(named: "AccentColor")),
        ]
        for surface in surfaces {
            for text in texts {
                let ratio = contrastRatio(text.resolvedColor(with: traits), surface.resolvedColor(with: traits))
                #expect(ratio >= 4.5, "\(text) on \(surface)")
            }
        }
    }

    private func contrastRatio(_ first: UIColor, _ second: UIColor) -> CGFloat {
        let values = [luminance(first), luminance(second)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    private func luminance(_ color: UIColor) -> CGFloat {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: nil)
        let linear = [red, green, blue].map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }
}
