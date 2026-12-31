import BodyMetrics
import SwiftUI

struct ClassificationCard: View {
    let standard: ClassificationStandard
    let current: BMICategory?

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .subheadline) private var dotSize = 12

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardTitle("classification.title")
            Text(standard.name)
                .font(.caption)
                .foregroundStyle(Theme.secondary)
                .padding(.bottom, 8)
            ForEach(standard.segments, id: \.category) { segment in
                row(segment, isCurrent: segment.category == current)
            }
        }
        .card()
    }

    private func row(_ segment: BMISegment, isCurrent: Bool) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "arrowtriangle.right.fill")
                .font(.caption2)
                .opacity(isCurrent ? 1 : 0)
                .accessibilityHidden(true)
            Circle()
                .fill(Theme.color(for: segment.category))
                .frame(width: dotSize, height: dotSize)
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(HStackLayout(spacing: 8))
            layout {
                Text(segment.category.name)
                    .frame(maxWidth: .infinity, alignment: .leading)
                range(segment)
                    .monospacedDigit()
                    .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                    .layoutPriority(1)
            }
        }
        .font(.subheadline.weight(isCurrent ? .heavy : .regular))
        .padding(.vertical, 8)
        .padding(.horizontal, 8)
        .background {
            if isCurrent {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.background)
                    .strokeBorder(Theme.color(for: segment.category), lineWidth: 2)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
    }

    private func range(_ segment: BMISegment) -> Text {
        let formatter = DisplayFormatter(locale: locale)
        let lower = segment.lowerBound.map(formatter.oneDecimal)
        let upper = segment.upperBound.map(formatter.oneDecimal)
        return switch (lower, upper) {
        case (let lower?, let upper?): Text("range \(lower) to \(upper)")
        case (let lower?, nil): Text("range from \(lower)")
        case (nil, let upper?): Text("range below \(upper)")
        case (nil, nil): Text(verbatim: "")
        }
    }
}
