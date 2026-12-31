import BodyMetrics
import SwiftUI

/// The colored ring with its ticks and boundary labels.
struct GaugeDial: View {
    let standard: ClassificationStandard

    @Environment(\.locale) private var locale

    var body: some View {
        let segments = standard.segments
        let formatter = DisplayFormatter(locale: locale)
        let boundaries = segments.compactMap(\.lowerBound).map { bound in
            let isMajor = bound == Decimal(185) / 10 || bound == 25
            return Boundary(
                degrees: GaugeScale.degrees(for: bound),
                label: isMajor ? formatter.oneDecimal(bound) : bound.formatted(.number.locale(locale)),
                isMajor: isMajor
            )
        }
        Canvas { context, size in
            let geometry = GaugeGeometry(size: size)
            for segment in segments {
                draw(segment, in: context, geometry)
            }
            for boundary in boundaries {
                drawTick(boundary, in: context, geometry)
            }
            // Major labels go first; a minor label that would collide is left out.
            var occupied: [CGRect] = []
            for boundary in boundaries.filter(\.isMajor) + boundaries.filter({ !$0.isMajor }).reversed() {
                drawLabel(boundary, in: context, geometry, avoiding: &occupied)
            }
        }
    }

    private struct Boundary {
        let degrees: Double
        let label: String
        let isMajor: Bool
    }

    private func draw(_ segment: BMISegment, in context: GraphicsContext, _ geometry: GaugeGeometry) {
        let halfGap = 0.45
        let start = segment.lowerBound.map { GaugeScale.degrees(for: $0) + halfGap } ?? 0
        let end = segment.upperBound.map { GaugeScale.degrees(for: $0) - halfGap } ?? 180
        var path = Path()
        path.addArc(
            center: geometry.center, radius: geometry.outerRadius,
            startAngle: .degrees(start + 180), endAngle: .degrees(end + 180), clockwise: false
        )
        path.addArc(
            center: geometry.center, radius: geometry.innerRadius,
            startAngle: .degrees(end + 180), endAngle: .degrees(start + 180), clockwise: true
        )
        path.closeSubpath()
        context.fill(path, with: .color(Theme.color(for: segment.category)))
    }

    private func drawTick(_ boundary: Boundary, in context: GraphicsContext, _ geometry: GaugeGeometry) {
        let width = geometry.outerRadius * 2
        let start = boundary.isMajor ? geometry.innerRadius : geometry.outerRadius + width * 0.006
        var path = Path()
        path.move(to: geometry.point(degrees: boundary.degrees, radius: start))
        path.addLine(to: geometry.point(degrees: boundary.degrees, radius: geometry.outerRadius + width * 0.022))
        context.stroke(
            path, with: .color(Theme.primary),
            style: StrokeStyle(lineWidth: width * (boundary.isMajor ? 0.011 : 0.005), lineCap: .round)
        )
    }

    private func drawLabel(
        _ boundary: Boundary, in context: GraphicsContext, _ geometry: GaugeGeometry,
        avoiding occupied: inout [CGRect]
    ) {
        let width = geometry.outerRadius * 2
        let text = context.resolve(
            Text(verbatim: boundary.label)
                .font(.system(
                    size: width * (boundary.isMajor ? 0.056 : 0.042),
                    weight: boundary.isMajor ? .heavy : .semibold, design: .rounded
                ))
                .foregroundStyle(boundary.isMajor ? Theme.primary : Theme.secondary)
        )
        let size = text.measure(in: CGSize(width: width, height: width))
        let direction = geometry.point(degrees: boundary.degrees, radius: 1)
        // Push wide labels out further where the arc is steep, so they clear the ring.
        let clearance = abs(direction.x - geometry.center.x) * size.width / 2
            + abs(direction.y - geometry.center.y) * size.height / 2
        let center = geometry.point(
            degrees: boundary.degrees, radius: geometry.outerRadius + width * 0.026 + clearance
        )
        let frame = CGRect(
            x: center.x - size.width / 2, y: center.y - size.height / 2,
            width: size.width, height: size.height
        )
        guard !occupied.contains(where: { $0.intersects(frame) }) else { return }
        occupied.append(frame)
        context.draw(text, in: frame)
    }
}
