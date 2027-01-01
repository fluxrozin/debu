import Foundation

public struct DisplayFormatter: Sendable {
    private let locale: Locale

    public init(locale: Locale = .current) {
        self.locale = locale
    }

    /// Heights and weights: one decimal place.
    public func oneDecimal(_ value: Decimal) -> String {
        string(value.roundedHalfUp(scale: 1), fractionDigits: 1)
    }

    /// Activity factors: two decimal places.
    public func factor(_ value: Decimal) -> String {
        string(value, fractionDigits: 2)
    }

    /// One decimal place, or two truncated ones when rounding would show a different band.
    public func bmi(for measurement: BodyMeasurement) -> String {
        let bmi = BMIEngine.bmi(for: measurement)
        let rounded = bmi.roundedHalfUp(scale: 1)
        if BMIBand.highest(where: { rounded >= $0 }) == BMIEngine.band(for: measurement) {
            return string(rounded, fractionDigits: 1)
        }
        return string(bmi.truncated(scale: 2), fractionDigits: 2)
    }

    private func string(_ value: Decimal, fractionDigits: Int) -> String {
        value.formatted(
            .number.precision(.fractionLength(fractionDigits)).grouping(.never).locale(locale)
        )
    }
}
