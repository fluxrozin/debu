import Foundation

public enum SpecCalculator {
    /// Height in cm minus weight in kg, truncated toward zero.
    public static func spec(for measurement: BodyMeasurement) -> Int {
        let difference = (measurement.heightCm - measurement.weightKg).truncated(scale: 0)
        return NSDecimalNumber(decimal: difference).intValue
    }
}
