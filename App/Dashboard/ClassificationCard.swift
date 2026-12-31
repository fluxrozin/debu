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
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        if isCurrent { arrow }
                        dot(segment)
                        Text(segment.category.name)
                    }
                    range(segment)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(spacing: 8) {
                    arrow
                        .opacity(isCurrent ? 1 : 0)
                    dot(segment)
                    Text(segment.category.name)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    range(segment)
                        .monospacedDigit()
                        .multilineTextAlignment(.trailing)
                        .layoutPriority(1)
                }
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

    private var arrow: some View {
        Image(systemName: "arrowtriangle.right.fill")
            .font(.caption2)
            .accessibilityHidden(true)
    }

    private func dot(_ segment: BMISegment) -> some View {
        Circle()
            .fill(Theme.color(for: segment.category))
            .frame(width: dotSize, height: dotSize)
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
