import SwiftUI

/// Segmented controls ignore Dynamic Type, so accessibility sizes get a menu instead.
private struct SegmentedOrMenu: ViewModifier {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            content.pickerStyle(.menu).tint(Theme.primary)
        } else {
            content.pickerStyle(.segmented)
        }
    }
}

extension View {
    /// For a `Picker` with a few short choices.
    func segmentedOrMenu() -> some View {
        modifier(SegmentedOrMenu())
    }
}
