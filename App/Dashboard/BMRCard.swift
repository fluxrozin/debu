import BodyMetrics
import SwiftUI

/// Opens the date of birth and sex when tapped.
struct BMRCard: View {
    let model: DashboardModel
    let edit: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var spacing = 6

    var body: some View {
        Button(action: edit) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: spacing) {
                    Text("bmr.title")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                        .accessibilityHidden(true)
                }
                content
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bmr")
    }

    @ViewBuilder
    private var content: some View {
        switch model.bmr() {
        case .noProfile:
            Text("bmr.setUp")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .multilineTextAlignment(.leading)
        case .noMeasurement(let age):
            value("—")
            basis(age)
        case .outOfRange(let age):
            value("—")
            let ages = model.settings.bmrEquation.ages
            Text("bmr.outOfRange \(ages.lowerBound) \(ages.upperBound)")
                .font(.caption)
                .multilineTextAlignment(.leading)
            basis(age)
        case .value(let kilocalories, let age):
            value(kilocalories.formatted())
            basis(age)
        }
    }

    private func value(_ text: String) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: spacing))
        return layout {
            Text(verbatim: text)
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .monospacedDigit()
            Text("bmr.unit")
                .font(.subheadline)
                .foregroundStyle(Theme.secondary)
        }
    }

    @ViewBuilder
    private func basis(_ age: Int) -> some View {
        if let sex = model.settings.bmrProfile?.sex {
            VStack(alignment: .leading, spacing: 2) {
                Text("bmr.basis \(age) \(Text(sex.name))")
                Text(model.settings.bmrEquation.name)
            }
            .font(.caption)
            .foregroundStyle(Theme.secondary)
            .multilineTextAlignment(.leading)
        }
    }
}
