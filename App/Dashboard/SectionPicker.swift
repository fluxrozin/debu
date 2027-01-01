import SwiftUI

/// Switches the lower half of the dashboard, so the inputs and the gauge stay in place.
struct SectionPicker: View {
    @Bindable var settings: SettingsStore

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // Segmented controls ignore Dynamic Type.
        if dynamicTypeSize.isAccessibilitySize {
            picker
                .pickerStyle(.menu)
                .tint(Theme.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            picker
                .pickerStyle(.segmented)
                .controlSize(.large)
        }
    }

    private var picker: some View {
        Picker("section.title", selection: $settings.dashboardSection) {
            ForEach(DashboardSection.allCases, id: \.self) { Text($0.name) }
        }
        .accessibilityIdentifier("section")
    }
}
