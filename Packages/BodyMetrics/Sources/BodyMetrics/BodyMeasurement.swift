import Foundation

/// Height and weight in canonical units. Always within the supported range.
public struct BodyMeasurement: Equatable, Sendable {
    public static let heightRangeCm: ClosedRange<Decimal> = 100...250
    public static let weightRangeKg: ClosedRange<Decimal> = 20...300

    public let heightCm: Decimal
    public let weightKg: Decimal

    public init?(heightCm: Decimal, weightKg: Decimal) {
        guard Self.heightRangeCm.contains(heightCm), Self.weightRangeKg.contains(weightKg) else {
            return nil
        }
        self.heightCm = heightCm
        self.weightKg = weightKg
    }
}
