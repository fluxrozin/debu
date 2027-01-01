import BodyMetrics
import SwiftUI

/// Total energy expenditure for the chosen activity level, with the other levels below it.
struct EnergySection: View {
    let energy: DashboardModel.Energy
    let edit: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("energy.title")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            VStack(alignment: .leading, spacing: 2) {
                KilocaloriesText(value: energy.selected.kilocalories)
                Text("energy.factor \(energy.selected.factor)")
                    .font(.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("energy")
            Button(action: edit) {
                HStack(spacing: 6) {
                    Text("activity.current \(Text(energy.selected.level.name))")
                        .multilineTextAlignment(.leading)
                    Image(systemName: "pencil")
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("activity")
            VStack(alignment: .leading, spacing: 4) {
                ForEach(energy.others, id: \.level) { other in
                    row(other)
                }
            }
            Text("energy.note")
                .font(.caption)
                .foregroundStyle(Theme.secondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func row(_ row: DashboardModel.Energy.Row) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return layout {
            Text(row.level.name)
            if !isLarge { Spacer() }
            Text(verbatim: row.kilocalories.formatted())
                .monospacedDigit()
                .fontWeight(.semibold)
            Text("bmr.unit")
                .foregroundStyle(Theme.secondary)
        }
        .font(.footnote)
        .accessibilityElement(children: .combine)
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
