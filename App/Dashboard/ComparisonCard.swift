import BodyMetrics
import SwiftUI

struct ComparisonCard: View {
    let model: DashboardModel
    let editBestWeight: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        let formatter = DisplayFormatter(locale: locale)
        VStack(alignment: .leading, spacing: 0) {
            CardTitle("comparison.title")
                .padding(.bottom, 10)
            ForEach(model.comparisonItems) { item in
                switch item {
                case .current:
                    current(formatter)
                        .padding(.vertical, 3)
                case .best(let weightKg):
                    best(weightKg, formatter)
                        .padding(.vertical, 3)
                case .reference(let reference):
                    row(reference, formatter)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                }
            }
            if model.settings.bestWeightKg == nil {
                setBestWeight
                    .padding(.vertical, 3)
            }
            Text("comparison.footnote")
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
                .padding(.top, 8)
        }
        .card()
    }

    private func current(_ formatter: DisplayFormatter) -> some View {
        ComparisonRow(
            name: "reference.current", note: nil,
            bmi: model.measurement.map { formatter.bmi(for: $0) },
            weight: model.measurement.map { Text(verbatim: weightText($0.weightKg, formatter)) },
            isBoundary: false
        )
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(Theme.background)
                .strokeBorder(Theme.primary, lineWidth: 2)
        }
        .accessibilityIdentifier("reference.current")
    }

    private func row(_ reference: WeightReference, _ formatter: DisplayFormatter) -> some View {
        ComparisonRow(
            name: reference.name, note: reference.note,
            bmi: formatter.oneDecimal(reference.bmi),
            weight: model.heightCm.map {
                Text(verbatim: weightText(reference.weightKg(heightCm: $0), formatter))
            },
            isBoundary: reference.kind == .medicalBoundary
        )
        .accessibilityIdentifier(reference.localizationKey)
    }

    private func best(_ weightKg: Decimal, _ formatter: DisplayFormatter) -> some View {
        let measurement = model.measurement(weightKg: weightKg)
        return Button(action: editBestWeight) {
            ComparisonRow(
                name: "bestWeight.title", note: bestWeightNote(measurement),
                bmi: measurement.map { formatter.bmi(for: $0) },
                weight: Text(verbatim: weightText(weightKg, formatter)),
                isBoundary: false, isEditable: true
            )
            .padding(12)
            .background(Theme.background, in: .rect(cornerRadius: 14))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("reference.best")
    }

    private var setBestWeight: some View {
        Button(action: editBestWeight) {
            Label("bestWeight.set", systemImage: "plus.circle")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.accentColor)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 12)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("reference.best")
    }

    private func weightText(_ weightKg: Decimal, _ formatter: DisplayFormatter) -> String {
        let unit = model.settings.weightUnit
        return "\(formatter.weight(weightKg, in: unit)) \(unit.symbol)"
    }

    private func bestWeightNote(_ measurement: BodyMeasurement?) -> LocalizedStringKey {
        guard let measurement else { return "bestWeight.note" }
        return "bestWeight.note \(Text(model.settings.standard.category(for: measurement).name))"
    }
}

private struct ComparisonRow: View {
    let name: LocalizedStringKey
    let note: LocalizedStringKey?
    let bmi: String?
    let weight: Text?
    let isBoundary: Bool
    var isEditable = false

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                // The pencil sits by the name, so the weights stay aligned on the right.
                HStack(spacing: 6) {
                    Text(name)
                    if isEditable {
                        Image(systemName: "pencil")
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)
                    }
                }
                .font(.subheadline.weight(isBoundary || note == nil ? .bold : .medium))
                if let note {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: dynamicTypeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                (weight ?? Text(verbatim: "—"))
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .monospacedDigit()
                Text(verbatim: "BMI \(bmi ?? "—")")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Theme.secondary)
            }
        }
        .overlay(alignment: .leading) {
            if isBoundary {
                Capsule()
                    .fill(Theme.primary)
                    .frame(width: 4)
                    .offset(x: -12)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
