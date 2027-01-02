import BodyMetrics
import Foundation

/// Height and weight as typed. Canonical values change only when a field is edited, so a field
/// that is not touched keeps its exact value, and switching units never accumulates rounding errors.
struct MeasurementInput {
    private(set) var heightUnit: HeightUnit
    private(set) var weightUnit: WeightUnit

    private(set) var heightState = InputState.empty
    private(set) var weightState = InputState.empty
    private(set) var centimetersText = ""
    private(set) var feetText = ""
    private(set) var inchesText = ""
    private(set) var weightText = ""

    private let validator: InputValidator
    private let formatter: DisplayFormatter

    init(heightCm: Decimal?, weightKg: Decimal?, heightUnit: HeightUnit, weightUnit: WeightUnit, locale: Locale) {
        self.heightUnit = heightUnit
        self.weightUnit = weightUnit
        validator = InputValidator(locale: locale)
        formatter = DisplayFormatter(locale: locale)
        if let heightCm { heightState = .valid(heightCm) }
        if let weightKg { weightState = .valid(weightKg) }
        refreshHeightText()
        refreshWeightText()
    }

    var heightCm: Decimal? {
        if case .valid(let height) = heightState { height } else { nil }
    }

    var weightKg: Decimal? {
        if case .valid(let weight) = weightState { weight } else { nil }
    }

    /// `nil` until both values are valid.
    var measurement: BodyMeasurement? {
        guard let heightCm, let weightKg else { return nil }
        return BodyMeasurement(heightCm: heightCm, weightKg: weightKg)
    }

    // Text fields can write back an unchanged value when focus moves; that is not an edit.

    mutating func editCentimeters(_ text: String) {
        guard text != centimetersText else { return }
        centimetersText = text
        heightState = validator.heightCentimeters(text)
    }

    mutating func editFeet(_ text: String) {
        guard text != feetText else { return }
        feetText = text
        heightState = validator.height(feet: feetText, inches: inchesText)
    }

    mutating func editInches(_ text: String) {
        guard text != inchesText else { return }
        inchesText = text
        heightState = validator.height(feet: feetText, inches: inchesText)
    }

    mutating func editWeight(_ text: String) {
        guard text != weightText else { return }
        weightText = text
        weightState = validator.weight(text, in: weightUnit)
    }

    mutating func setHeightUnit(_ unit: HeightUnit) {
        guard unit != heightUnit else { return }
        heightUnit = unit
        refreshHeightText()
    }

    mutating func setWeightUnit(_ unit: WeightUnit) {
        guard unit != weightUnit else { return }
        weightUnit = unit
        refreshWeightText()
    }

    mutating func clear() {
        heightState = .empty
        weightState = .empty
        refreshHeightText()
        refreshWeightText()
    }

    /// Text that is not a valid value has no meaning in another unit, so it is cleared.
    private mutating func refreshHeightText() {
        centimetersText = ""
        feetText = ""
        inchesText = ""
        guard let heightCm else {
            heightState = .empty
            return
        }
        switch heightUnit {
        case .centimeters:
            centimetersText = formatter.oneDecimal(heightCm)
        case .feetInches:
            let value = UnitConverter.displayFeetInches(fromCentimeters: heightCm)
            feetText = String(value.feet)
            inchesText = formatter.oneDecimal(value.inches)
        }
    }

    private mutating func refreshWeightText() {
        guard let weightKg else {
            weightText = ""
            weightState = .empty
            return
        }
        weightText = formatter.weight(weightKg, in: weightUnit)
    }
}
