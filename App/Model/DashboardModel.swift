import BodyMetrics
import Foundation
import Observation

/// Holds the input and the settings, and derives every result on the dashboard from them.
@MainActor @Observable
final class DashboardModel {
    let settings: SettingsStore
    private(set) var input: MeasurementInput

    @ObservationIgnored let formatter: DisplayFormatter
    @ObservationIgnored private let validator: InputValidator

    init(settings: SettingsStore, locale: Locale = .current) {
        self.settings = settings
        validator = InputValidator(locale: locale)
        formatter = DisplayFormatter(locale: locale)
        input = MeasurementInput(
            heightCm: settings.savedHeightCm.flatMap { BodyMeasurement.heightRangeCm.contains($0) ? $0 : nil },
            weightKg: settings.savedWeightKg.flatMap { BodyMeasurement.weightRangeKg.contains($0) ? $0 : nil },
            heightUnit: settings.heightUnit, weightUnit: settings.weightUnit, locale: locale)
    }

    var measurement: BodyMeasurement? { input.measurement }

    var heightCm: Decimal? { input.heightCm }

    /// With the unit, in the unit being shown. `nil` without a valid height.
    var heightDescription: String? {
        heightCm.map { height in
            switch settings.heightUnit {
            case .centimeters:
                return "\(formatter.oneDecimal(height)) cm"
            case .feetInches:
                let value = UnitConverter.displayFeetInches(fromCentimeters: height)
                return "\(value.feet) ft \(formatter.oneDecimal(value.inches)) in"
            }
        }
    }

    var weightDescription: String? {
        input.weightKg.map { formatter.weightWithUnit($0, in: settings.weightUnit) }
    }

    /// Any weight at the entered height.
    func measurement(weightKg: Decimal) -> BodyMeasurement? {
        heightCm.flatMap { BodyMeasurement(heightCm: $0, weightKg: weightKg) }
    }

    /// Interprets text in the selected weight unit.
    func parseWeight(_ text: String) -> InputState {
        validator.weight(text, in: settings.weightUnit)
    }

    /// Interprets text as a BMI and returns the matching weight at the entered height.
    func parseBMI(_ text: String) -> InputState {
        heightCm.map { validator.weight(bmi: text, heightCm: $0) } ?? .empty
    }

    /// Without the unit symbol.
    func weightText(_ weightKg: Decimal) -> String {
        formatter.weight(weightKg, in: settings.weightUnit)
    }

    /// Empty without a height.
    func bmiText(weightKg: Decimal) -> String {
        measurement(weightKg: weightKg).map { formatter.bmi(for: $0) } ?? ""
    }

    func editCentimeters(_ text: String) { edit { $0.editCentimeters(text) } }
    func editFeet(_ text: String) { edit { $0.editFeet(text) } }
    func editInches(_ text: String) { edit { $0.editInches(text) } }
    func editWeight(_ text: String) { edit { $0.editWeight(text) } }

    func setHeightUnit(_ unit: HeightUnit) {
        guard unit != settings.heightUnit else { return }
        settings.heightUnit = unit
        input.setHeightUnit(unit)
    }

    func setWeightUnit(_ unit: WeightUnit) {
        guard unit != settings.weightUnit else { return }
        settings.weightUnit = unit
        input.setWeightUnit(unit)
    }

    func reset() {
        input.clear()
        settings.savedHeightCm = nil
        settings.savedWeightKg = nil
    }

    /// The last valid values stay saved while a field is empty or invalid.
    private func edit(_ change: (inout MeasurementInput) -> Void) {
        change(&input)
        if let heightCm = input.heightCm { settings.savedHeightCm = heightCm }
        if let weightKg = input.weightKg { settings.savedWeightKg = weightKg }
    }
}
