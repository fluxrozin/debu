import Foundation

/// The finest BMI bands. Both standards are groupings of these.
public enum BMIBand: Int, CaseIterable, Sendable {
    case below16, from16, from17, from18_5, from25, from30, from35, from40

    /// Inclusive lower bound.
    public var lowerBound: Decimal? {
        switch self {
        case .below16: nil
        case .from16: 16
        case .from17: 17
        case .from18_5: Decimal(185) / 10
        case .from25: 25
        case .from30: 30
        case .from35: 35
        case .from40: 40
        }
    }

    /// Exclusive upper bound.
    public var upperBound: Decimal? {
        BMIBand(rawValue: rawValue + 1)?.lowerBound
    }

    static func highest(where reaches: (Decimal) -> Bool) -> BMIBand {
        allCases.last { $0.lowerBound.map(reaches) ?? true } ?? .below16
    }
}

public enum BMIEngine {
    /// Use for display and gauge position only; classify with `band(for:)`.
    public static func bmi(for measurement: BodyMeasurement) -> Decimal {
        measurement.weightKg * 10_000 / (measurement.heightCm * measurement.heightCm)
    }

    /// Compares without dividing, so exact boundary values are never misclassified.
    public static func band(for measurement: BodyMeasurement) -> BMIBand {
        let scaledWeight = measurement.weightKg * 10_000
        let heightSquared = measurement.heightCm * measurement.heightCm
        return .highest { scaledWeight >= $0 * heightSquared }
    }
}
