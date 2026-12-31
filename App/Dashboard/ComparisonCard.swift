import BodyMetrics
import SwiftUI

struct ComparisonCard: View {
    let measurement: BodyMeasurement?
    let unit: WeightUnit
    let showsNonMedical: Bool

    @Environment(\.locale) private var locale

    var body: some View {
        let formatter = DisplayFormatter(locale: locale)
        VStack(alignment: .leading, spacing: 0) {
            CardTitle("comparison.title")
                .padding(.bottom, 10)
            ComparisonRow(
                name: "reference.current", note: nil,
                bmi: measurement.map { formatter.bmi(for: $0) },
                weight: measurement.map { Text(verbatim: "\(formatter.weight($0.weightKg, in: unit)) \(unit.symbol)") },
                isBoundary: false
            )
            .padding(12)
            .background(Theme.background, in: .rect(cornerRadius: 14))
            .padding(.bottom, 6)

            ForEach(WeightReferenceCatalog.all.filter { showsNonMedical || $0.kind != .nonMedical }) { reference in
                let isBoundary = reference.kind == .medicalBoundary
                ComparisonRow(
                    name: reference.name, note: reference.note,
                    bmi: formatter.oneDecimal(reference.bmi),
                    weight: measurement.map {
                        let weight = formatter.weight(reference.weightKg(heightCm: $0.heightCm), in: unit)
                        let text = "\(weight) \(unit.symbol)"
                        return isBoundary ? Text("approximately \(text)") : Text(verbatim: text)
                    },
                    isBoundary: isBoundary
                )
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .accessibilityIdentifier(reference.localizationKey)
            }
            Text("comparison.footnote")
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
                .padding(.top, 8)
        }
        .card()
    }
}

private struct ComparisonRow: View {
    let name: LocalizedStringKey
    let note: LocalizedStringKey?
    let bmi: String?
    let weight: Text?
    let isBoundary: Bool

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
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
