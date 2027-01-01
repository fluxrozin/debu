import BodyMetrics
import Foundation

/// Unsaved edits to a record. A field that is not touched keeps its exact stored value.
struct RecordDraft {
    let heightUnit: HeightUnit
    let weightUnit: WeightUnit
    var date: Date

    private(set) var centimetersText = ""
    private(set) var feetText = ""
    private(set) var inchesText = ""
    private(set) var weightText = ""
    private(set) var heightState = InputState.empty
    private(set) var weightState = InputState.empty

    private let id: UUID
    private let validator: InputValidator

    /// `record` is `nil` for a new record, which starts from the last height.
    init(
        record: HistoryRecord?, lastHeightCm: Decimal?, heightUnit: HeightUnit, weightUnit: WeightUnit,
        now: Date = .now, locale: Locale = .current
    ) {
        self.heightUnit = heightUnit
        self.weightUnit = weightUnit
        id = record?.id ?? UUID()
        date = record?.date ?? now
        validator = InputValidator(locale: locale)
        let formatter = DisplayFormatter(locale: locale)
        if let height = record?.measurement.heightCm ?? lastHeightCm {
            heightState = .valid(height)
            switch heightUnit {
            case .centimeters:
                centimetersText = formatter.oneDecimal(height)
            case .feetInches:
                let value = UnitConverter.displayFeetInches(fromCentimeters: height)
                feetText = String(value.feet)
                inchesText = formatter.oneDecimal(value.inches)
            }
        }
        if let weight = record?.measurement.weightKg {
            weightState = .valid(weight)
            weightText = formatter.weight(weight, in: weightUnit)
        }
    }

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

    /// `nil` until both values are valid.
    var record: HistoryRecord? {
        guard case .valid(let height) = heightState, case .valid(let weight) = weightState,
            let measurement = BodyMeasurement(heightCm: height, weightKg: weight)
        else { return nil }
        return HistoryRecord(id: id, date: date, measurement: measurement)
    }
}
