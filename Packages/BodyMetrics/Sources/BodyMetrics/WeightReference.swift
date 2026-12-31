import Foundation

/// A weight derived from height and a fixed BMI. Not a recommended weight.
public struct WeightReference: Equatable, Sendable, Identifiable {
    public enum ID: String, CaseIterable, Sendable {
        case normalUpperBoundary, standard, beauty, normalLowerBoundary, cinderella, model
    }

    public enum Kind: Sendable {
        case medicalBoundary, medicalStandard, nonMedical
    }

    public let id: ID
    public let bmi: Decimal
    public let kind: Kind

    public var isUnderweight: Bool { bmi < Decimal(185) / 10 }

    public func weightKg(heightCm: Decimal) -> Decimal {
        bmi * heightCm * heightCm / 10_000
    }
}

public enum WeightReferenceCatalog {
    /// Descending by BMI, which is also the display order.
    public static let all: [WeightReference] = [
        WeightReference(id: .normalUpperBoundary, bmi: 25, kind: .medicalBoundary),
        WeightReference(id: .standard, bmi: 22, kind: .medicalStandard),
        WeightReference(id: .beauty, bmi: 20, kind: .nonMedical),
        WeightReference(id: .normalLowerBoundary, bmi: Decimal(185) / 10, kind: .medicalBoundary),
        WeightReference(id: .cinderella, bmi: 18, kind: .nonMedical),
        WeightReference(id: .model, bmi: 17, kind: .nonMedical),
    ]
}
