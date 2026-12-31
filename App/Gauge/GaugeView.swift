import BodyMetrics
import SwiftUI

struct GaugeView: View {
    /// `nil` while there is no valid input.
    let reading: GaugeReading?
    let standard: ClassificationStandard

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize = 76
    @ScaledMetric(relativeTo: .title2) private var dotSize = 16

    var body: some View {
        VStack(spacing: 4) {
            dial
            Text(verbatim: reading?.bmiText ?? "—")
                .font(.system(size: numberSize, weight: .black, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
            if let reading {
                Label {
                    Text(reading.category.name)
                } icon: {
                    Circle()
                        .fill(Theme.color(for: reading.category))
                        .frame(width: dotSize, height: dotSize)
                }
                .font(.title2.bold())
                if reading.isOutsideGauge {
                    Text("gauge.outside")
                        .font(.subheadline.weight(.semibold))
                }
            } else {
                Text("gauge.empty")
                    .font(.title2.bold())
                    .foregroundStyle(Theme.secondary)
            }
            Text(standard.name)
                .font(.footnote)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Theme.primary)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: reading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityIdentifier("gauge")
    }

    private var dial: some View {
        GaugeDial(standard: standard)
            .opacity(reading == nil ? 0.3 : 1)
            .overlay {
                let needle = GaugeNeedle(degrees: reading?.degrees ?? 0)
                // The outline sits behind the fill so it never eats into the tip.
                needle
                    .stroke(Theme.background, style: StrokeStyle(lineWidth: 5, lineJoin: .round))
                    .overlay { needle.fill(Theme.primary) }
                    .opacity(reading == nil ? 0 : 1)
            }
            .aspectRatio(GaugeGeometry.aspectRatio, contentMode: .fit)
    }

    private var accessibilityText: Text {
        guard let reading else { return Text("gauge.empty") }
        let summary = Text("BMI \(reading.bmiText), \(Text(reading.category.name)), \(Text(standard.name))")
        return reading.isOutsideGauge ? Text("\(summary), \(Text("gauge.outside"))") : summary
    }
}
