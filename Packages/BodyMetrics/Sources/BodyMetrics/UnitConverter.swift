import Foundation

public enum HeightUnit: String, CaseIterable, Sendable { case centimeters, feetInches }
public enum WeightUnit: String, CaseIterable, Sendable { case kilograms, pounds }

public struct FeetInches: Equatable, Sendable {
    public let feet: Int
    public let inches: Decimal

    public init(feet: Int, inches: Decimal) {
        self.feet = feet
        self.inches = inches
    }
}

public enum UnitConverter {
    public static let cmPerInch = Decimal(254) / 100
    public static let kgPerPound = Decimal(45_359_237) / 100_000_000

    public static func centimeters(from height: FeetInches) -> Decimal {
        (Decimal(height.feet) * 12 + height.inches) * cmPerInch
    }

    public static func kilograms(fromPounds pounds: Decimal) -> Decimal {
        pounds * kgPerPound
    }

    /// For display only; never write the result back to the canonical value.
    public static func pounds(fromKilograms kilograms: Decimal) -> Decimal {
        kilograms / kgPerPound
    }

    /// For display only. Rounds the total first, so inches never show as 12.0.
    public static func displayFeetInches(fromCentimeters centimeters: Decimal) -> FeetInches {
        let totalInches = (centimeters / cmPerInch).roundedHalfUp(scale: 1)
        let feet = (totalInches / 12).truncated(scale: 0)
        return FeetInches(
            feet: NSDecimalNumber(decimal: feet).intValue,
            inches: totalInches - feet * 12
        )
    }
}
