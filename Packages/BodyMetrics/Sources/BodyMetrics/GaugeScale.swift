import Foundation

public enum GaugeScale {
    public enum Position: Sendable { case below, inside, above }

    public static let range: ClosedRange<Decimal> = 12...45

    public static func position(of bmi: Decimal) -> Position {
        if bmi < range.lowerBound { return .below }
        return bmi > range.upperBound ? .above : .inside
    }

    /// Degrees clockwise from the left end, clamped to 0...180.
    public static func degrees(for bmi: Decimal) -> Double {
        let clamped = min(max(bmi, range.lowerBound), range.upperBound)
        let ratio = (clamped - range.lowerBound) / (range.upperBound - range.lowerBound)
        return NSDecimalNumber(decimal: ratio).doubleValue * 180
    }
}
