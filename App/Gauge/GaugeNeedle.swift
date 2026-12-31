import SwiftUI

/// A teardrop with its round end on the gauge center.
struct GaugeNeedle: Shape {
    var degrees: Double

    var animatableData: Double {
        get { degrees }
        set { degrees = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let geometry = GaugeGeometry(size: rect.size)
        // Tangent points from the tip to the hub circle.
        let tangent = acos(geometry.hubRadius / geometry.needleLength) * 180 / .pi
        var path = Path()
        path.move(to: geometry.point(degrees: degrees, radius: geometry.needleLength))
        path.addLine(to: geometry.point(degrees: degrees + tangent, radius: geometry.hubRadius))
        path.addArc(
            center: geometry.center, radius: geometry.hubRadius,
            startAngle: .degrees(degrees + 180 + tangent),
            endAngle: .degrees(degrees + 180 + 360 - tangent), clockwise: false
        )
        path.closeSubpath()
        return path
    }
}
