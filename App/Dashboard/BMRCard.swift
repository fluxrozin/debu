import BodyMetrics
import SwiftUI

/// The upper part opens the date of birth and sex. Total energy appears once there is a basal rate.
struct BMRCard: View {
    let model: DashboardModel
    let edit: () -> Void

    @ScaledMetric(relativeTo: .caption) private var spacing = 6

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            basalRate
            if let energy = model.energy() {
                Divider()
                EnergySection(energy: energy, settings: model.settings)
            }
        }
        .card()
    }

    private var basalRate: some View {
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
            .frame(maxWidth: .infinity, alignment: .leading)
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
            KilocaloriesText(value: nil)
            basis(age)
        case .outOfRange(let age):
            KilocaloriesText(value: nil)
            let ages = model.settings.bmrEquation.ages
            Text("bmr.outOfRange \(ages.lowerBound) \(ages.upperBound)")
                .font(.caption)
                .multilineTextAlignment(.leading)
            basis(age)
        case .value(let kilocalories, let age):
            KilocaloriesText(value: kilocalories)
            basis(age)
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
