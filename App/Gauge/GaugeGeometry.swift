import CoreGraphics
import Foundation

/// Degrees run clockwise from the left end (0) over the top (90) to the right end (180).
struct GaugeGeometry {
    static let aspectRatio: CGFloat = 1 / 0.55

    let center: CGPoint
    let outerRadius: CGFloat
    let hubRadius: CGFloat

    var innerRadius: CGFloat { outerRadius * 0.62 }
    var needleLength: CGFloat { outerRadius * 0.82 }

    init(size: CGSize) {
        let labelMargin = size.width * 0.08
        hubRadius = size.width * 0.04
        outerRadius = max(0, size.width / 2 - labelMargin)
        center = CGPoint(x: size.width / 2, y: size.width / 2)
    }

    func point(degrees: Double, radius: CGFloat) -> CGPoint {
        let radians = (degrees + 180) * .pi / 180
        return CGPoint(
            x: center.x + radius * CGFloat(cos(radians)),
            y: center.y + radius * CGFloat(sin(radians))
        )
    }
}
