import BodyMetrics
import Foundation
import Observation

/// Holds the input. Canonical values change only when the user edits a field,
/// so switching units back and forth never accumulates rounding errors.
@MainActor @Observable
final class DashboardModel {
    let settings: SettingsStore

    private(set) var heightState = InputState.empty
    private(set) var weightState = InputState.empty
    private(set) var centimetersText = ""
    private(set) var feetText = ""
    private(set) var inchesText = ""
    private(set) var weightText = ""

    @ObservationIgnored private let validator: InputValidator
    @ObservationIgnored private let formatter: DisplayFormatter

    init(settings: SettingsStore, locale: Locale = .current) {
        self.settings = settings
        validator = InputValidator(locale: locale)
        formatter = DisplayFormatter(locale: locale)
        if let height = settings.savedHeightCm, BodyMeasurement.heightRangeCm.contains(height) {
            heightState = .valid(height)
        }
        if let weight = settings.savedWeightKg, BodyMeasurement.weightRangeKg.contains(weight) {
            weightState = .valid(weight)
        }
        refreshHeightText()
        refreshWeightText()
    }

    var measurement: BodyMeasurement? {
        guard case .valid(let weight) = weightState else { return nil }
        return measurement(weightKg: weight)
    }

    var heightCm: Decimal? {
        if case .valid(let height) = heightState { height } else { nil }
    }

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
        guard case .valid(let weight) = weightState else { return nil }
        return "\(formatter.weight(weight, in: settings.weightUnit)) \(settings.weightUnit.symbol)"
    }

    /// Any weight at the entered height.
    func measurement(weightKg: Decimal) -> BodyMeasurement? {
        heightCm.flatMap { BodyMeasurement(heightCm: $0, weightKg: weightKg) }
    }

    enum BMR: Equatable {
        case noProfile
        case noMeasurement(age: Int)
        case outOfRange(age: Int)
        case value(kilocalories: Int, age: Int)
    }

    func bmr(at now: Date = .now) -> BMR {
        // No age means the clock was set to before the date of birth.
        guard let profile = settings.bmrProfile, let age = profile.birth.age(at: now) else { return .noProfile }
        guard settings.bmrEquation.ages.contains(age) else { return .outOfRange(age: age) }
        guard let measurement,
            let value = settings.bmrEquation.kilocalories(for: measurement, age: age, sex: profile.sex)
        else { return .noMeasurement(age: age) }
        return .value(kilocalories: value, age: age)
    }

    struct Energy: Equatable {
        struct Row: Equatable {
            let level: ActivityLevel
            let factor: String
            let kilocalories: Int
        }

        let selected: Row
        let others: [Row]
    }

    /// `nil` without a basal metabolic rate.
    func energy(at now: Date = .now) -> Energy? {
        guard let profile = settings.bmrProfile, let age = profile.birth.age(at: now), let measurement else { return nil }
        let rows = ActivityLevel.allCases.compactMap { level -> Energy.Row? in
            guard let factor = level.factor(age: age),
                let value = settings.bmrEquation.totalKilocalories(
                    for: measurement, age: age, sex: profile.sex, activity: level)
            else { return nil }
            return Energy.Row(level: level, factor: formatter.factor(factor), kilocalories: value)
        }
        // From age 75 there is no "high" level, so the one below it takes over.
        let selected = rows.first { $0.level == settings.activityLevel } ?? rows.last
        guard let selected else { return nil }
        return Energy(selected: selected, others: rows.filter { $0 != selected })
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

    // Text fields can write back an unchanged value when focus moves; that is not an edit.

    func editCentimeters(_ text: String) {
        guard text != centimetersText else { return }
        centimetersText = text
        updateHeight(validator.heightCentimeters(text))
    }

    func editFeet(_ text: String) {
        guard text != feetText else { return }
        feetText = text
        updateHeight(validator.height(feet: feetText, inches: inchesText))
    }

    func editInches(_ text: String) {
        guard text != inchesText else { return }
        inchesText = text
        updateHeight(validator.height(feet: feetText, inches: inchesText))
    }

    func editWeight(_ text: String) {
        guard text != weightText else { return }
        weightText = text
        weightState = parseWeight(text)
        if case .valid(let weight) = weightState { settings.savedWeightKg = weight }
    }

    func setHeightUnit(_ unit: HeightUnit) {
        guard unit != settings.heightUnit else { return }
        settings.heightUnit = unit
        refreshHeightText()
    }

    func setWeightUnit(_ unit: WeightUnit) {
        guard unit != settings.weightUnit else { return }
        settings.weightUnit = unit
        refreshWeightText()
    }

    func reset() {
        heightState = .empty
        weightState = .empty
        settings.savedHeightCm = nil
        settings.savedWeightKg = nil
        refreshHeightText()
        refreshWeightText()
    }

    private func updateHeight(_ state: InputState) {
        heightState = state
        if case .valid(let height) = state { settings.savedHeightCm = height }
    }

    /// Text that is not a valid value has no meaning in another unit, so it is cleared.
    private func refreshHeightText() {
        centimetersText = ""
        feetText = ""
        inchesText = ""
        guard case .valid(let height) = heightState else {
            heightState = .empty
            return
        }
        switch settings.heightUnit {
        case .centimeters:
            centimetersText = formatter.oneDecimal(height)
        case .feetInches:
            let value = UnitConverter.displayFeetInches(fromCentimeters: height)
            feetText = String(value.feet)
            inchesText = formatter.oneDecimal(value.inches)
        }
    }

    private func refreshWeightText() {
        guard case .valid(let weight) = weightState else {
            weightText = ""
            weightState = .empty
            return
        }
        weightText = formatter.weight(weight, in: settings.weightUnit)
    }
}
