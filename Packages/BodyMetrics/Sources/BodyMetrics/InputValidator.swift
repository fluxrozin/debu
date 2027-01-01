import Foundation

/// The associated value is in canonical units (cm or kg).
public enum InputState: Equatable, Sendable {
    case empty
    case invalid
    case outOfRange(Decimal)
    case valid(Decimal)
}

public struct InputValidator: Sendable {
    private let decimalSeparator: String

    public init(locale: Locale = .current) {
        decimalSeparator = locale.decimalSeparator ?? "."
    }

    public func heightCentimeters(_ text: String) -> InputState {
        state(text, range: BodyMeasurement.heightRangeCm) { $0 }
    }

    public func weightKilograms(_ text: String) -> InputState {
        state(text, range: BodyMeasurement.weightRangeKg) { $0 }
    }

    public func weightPounds(_ text: String) -> InputState {
        state(text, range: BodyMeasurement.weightRangeKg, convert: UnitConverter.kilograms(fromPounds:))
    }

    public func weight(_ text: String, in unit: WeightUnit) -> InputState {
        switch unit {
        case .kilograms: weightKilograms(text)
        case .pounds: weightPounds(text)
        }
    }

    /// The result is the weight in kilograms that gives this BMI at the height.
    public func weight(bmi text: String, heightCm: Decimal) -> InputState {
        state(text, range: BodyMeasurement.weightRangeKg) { $0 * heightCm * heightCm / 10_000 }
    }

    /// Blank inches count as zero; blank feet mean the height is not entered yet.
    public func height(feet feetText: String, inches inchesText: String) -> InputState {
        let feet = parse(feetText)
        let inches = parse(inchesText)
        if feet == .invalid || inches == .invalid { return .invalid }
        guard case .number(let feetValue) = feet else { return .empty }

        var inchesValue: Decimal = 0
        if case .number(let value) = inches { inchesValue = value }
        guard feetValue.truncated(scale: 0) == feetValue, inchesValue >= 0, inchesValue < 12 else {
            return .invalid
        }
        let centimeters = (feetValue * 12 + inchesValue) * UnitConverter.cmPerInch
        return check(centimeters, in: BodyMeasurement.heightRangeCm)
    }

    private enum Parsed: Equatable {
        case empty, invalid, number(Decimal)
    }

    private func state(
        _ text: String, range: ClosedRange<Decimal>, convert: (Decimal) -> Decimal
    ) -> InputState {
        switch parse(text) {
        case .empty: .empty
        case .invalid: .invalid
        case .number(let value): check(convert(value), in: range)
        }
    }

    private func check(_ value: Decimal, in range: ClosedRange<Decimal>) -> InputState {
        range.contains(value) ? .valid(value) : .outOfRange(value)
    }

    /// Strict on purpose: `Decimal(string:)` accepts trailing garbage such as "170abc".
    private func parse(_ text: String) -> Parsed {
        // Compatibility mapping turns full-width digits and punctuation into ASCII.
        var rest = Substring(
            text.precomposedStringWithCompatibilityMapping
                .trimmingCharacters(in: .whitespacesAndNewlines)
        )
        if rest.isEmpty { return .empty }

        let isNegative = rest.hasPrefix("-") || rest.hasPrefix("\u{2212}")
        if isNegative { rest = rest.dropFirst() }

        let parts = String(rest).components(separatedBy: decimalSeparator)
        guard parts.count <= 2 else { return .invalid }
        let digits = parts.joined()
        // The cap keeps later multiplications well inside Decimal's 38 digits.
        guard !digits.isEmpty, digits.count <= 12 else { return .invalid }

        var value: Decimal = 0
        for character in digits {
            guard character.unicodeScalars.count == 1,
                character.unicodeScalars.first?.properties.generalCategory == .decimalNumber,
                let digit = character.wholeNumberValue
            else { return .invalid }
            value = value * 10 + Decimal(digit)
        }
        if parts.count == 2 {
            for _ in parts[1] { value /= 10 }
        }
        return .number(isNegative ? -value : value)
    }
}
