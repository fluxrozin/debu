import BodyMetrics
import SwiftUI

/// Total energy expenditure for the chosen activity level, with the other levels below it.
struct EnergySection: View {
    let energy: DashboardModel.Energy
    @Bindable var settings: SettingsStore

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("energy.title")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            // Segmented controls ignore Dynamic Type.
            if dynamicTypeSize.isAccessibilitySize {
                levelPicker
                    .pickerStyle(.menu)
                    .tint(Theme.primary)
            } else {
                levelPicker
                    .pickerStyle(.segmented)
            }
            VStack(alignment: .leading, spacing: 2) {
                KilocaloriesText(value: energy.selected.kilocalories)
                Text("energy.factor \(energy.selected.factor)")
                Text(energy.selected.level.detail)
            }
            .font(.caption)
            .foregroundStyle(Theme.secondary)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("energy")
            VStack(alignment: .leading, spacing: 4) {
                ForEach(energy.others, id: \.level) { other in
                    HStack(alignment: .firstTextBaseline) {
                        Text(other.level.name)
                        Spacer()
                        Text(verbatim: other.kilocalories.formatted())
                            .monospacedDigit()
                            .fontWeight(.semibold)
                        Text("bmr.unit")
                            .foregroundStyle(Theme.secondary)
                    }
                    .font(.footnote)
                    .accessibilityElement(children: .combine)
                }
            }
            Text("energy.note")
                .font(.caption)
                .foregroundStyle(Theme.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var levelPicker: some View {
        Picker("activity.title", selection: Binding(
            get: { energy.selected.level }, set: { settings.activityLevel = $0 }
        )) {
            ForEach(energy.levels, id: \.self) { Text($0.name) }
        }
    }
}

struct KilocaloriesText: View {
    /// `nil` shows a dash.
    let value: Int?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var spacing = 6

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: spacing))
        layout {
            Text(verbatim: value?.formatted() ?? "—")
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .foregroundStyle(Theme.primary)
                .monospacedDigit()
            Text("bmr.unit")
                .font(.subheadline)
                .foregroundStyle(Theme.secondary)
        }
    }
}
