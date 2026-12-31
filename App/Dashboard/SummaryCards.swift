import BodyMetrics
import SwiftUI

struct SummaryCards: View {
    let measurement: BodyMeasurement?
    @Bindable var settings: SettingsStore

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text("spec.title")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                Text(verbatim: measurement.map { SpecCalculator.spec(for: $0).formatted() } ?? "—")
                    .font(.system(.largeTitle, design: .rounded, weight: .black))
                    .monospacedDigit()
                Text("spec.caption")
                    .font(.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("spec")
            .card()

            VStack(alignment: .leading, spacing: 10) {
                Text("standard.title")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.secondary)
                // Segmented controls ignore Dynamic Type.
                if dynamicTypeSize.isAccessibilitySize {
                    standardPicker
                        .pickerStyle(.menu)
                        .tint(Theme.primary)
                } else {
                    standardPicker
                        .pickerStyle(.segmented)
                }
            }
            .card()
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var standardPicker: some View {
        Picker("standard.title", selection: $settings.standard) {
            ForEach(ClassificationStandard.allCases, id: \.self) { Text($0.shortName) }
        }
    }
}
