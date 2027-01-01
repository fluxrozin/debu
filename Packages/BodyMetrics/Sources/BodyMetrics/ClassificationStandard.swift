import Foundation

public enum BMICategory: String, CaseIterable, Sendable {
    case jassoUnderweight, jassoNormal, jassoObese1, jassoObese2, jassoObese3, jassoObese4
    case whoSevereThinness, whoModerateThinness, whoMildThinness, whoNormal
    case whoOverweight, whoObese1, whoObese2, whoObese3
}

/// One row of the classification list, and one segment of the gauge.
public struct BMISegment: Equatable, Sendable {
    public let category: BMICategory
    /// Inclusive.
    public let lowerBound: Decimal?
    /// Exclusive.
    public let upperBound: Decimal?
}

public enum ClassificationStandard: String, CaseIterable, Sendable {
    case jasso, who

    /// Applies to the first launch only; afterwards the user's choice is kept.
    public static func initial(forLanguageCode code: String?) -> ClassificationStandard {
        code == "ja" ? .jasso : .who
    }

    public func category(for measurement: BodyMeasurement) -> BMICategory {
        category(for: BMIEngine.band(for: measurement))
    }

    public func category(for band: BMIBand) -> BMICategory {
        switch self {
        case .jasso:
            switch band {
            case .below16, .from16, .from17: .jassoUnderweight
            case .from18_5: .jassoNormal
            case .from25: .jassoObese1
            case .from30: .jassoObese2
            case .from35: .jassoObese3
            case .from40: .jassoObese4
            }
        case .who:
            switch band {
            case .below16: .whoSevereThinness
            case .from16: .whoModerateThinness
            case .from17: .whoMildThinness
            case .from18_5: .whoNormal
            case .from25: .whoOverweight
            case .from30: .whoObese1
            case .from35: .whoObese2
            case .from40: .whoObese3
            }
        }
    }

    public var segments: [BMISegment] {
        BMIBand.allCases.reduce(into: []) { result, band in
            let category = category(for: band)
            let lower = result.last?.category == category
                ? result.removeLast().lowerBound
                : band.lowerBound
            result.append(BMISegment(category: category, lowerBound: lower, upperBound: band.upperBound))
        }
    }
}
