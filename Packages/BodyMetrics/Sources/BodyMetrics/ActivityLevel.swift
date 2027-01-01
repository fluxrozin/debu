import Foundation

/// Physical activity levels from the Dietary Reference Intakes for Japanese (2025), energy chapter, table 4.
public enum ActivityLevel: String, CaseIterable, Sendable {
    case low, moderate, high

    /// Total energy expenditure divided by the basal metabolic rate.
    /// `nil` for minors, and for high activity from age 75, which the table leaves out.
    public func factor(age: Int) -> Decimal? {
        let hundredths: Int? = switch (self, age) {
        case (_, ..<18): nil
        case (.low, ..<75): 150
        case (.low, _): 140
        case (.moderate, ..<65): 175
        case (.moderate, _): 170
        case (.high, ..<65): 200
        case (.high, ..<75): 190
        case (.high, _): nil
        }
        return hundredths.map { Decimal($0) / 100 }
    }
}
