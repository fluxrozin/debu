import BodyMetrics
import Foundation
import Observation

enum Appearance: String, CaseIterable {
    case system, light, dark
}

/// What the dashboard shows below the gauge.
enum DashboardSection: String, CaseIterable {
    case weight, metabolism
}

enum MeasurementUnits: String, CaseIterable {
    case metric, imperial

    var height: HeightUnit { self == .metric ? .centimeters : .feetInches }
    var weight: WeightUnit { self == .metric ? .kilograms : .pounds }
}

/// User preferences and the last valid input, kept in UserDefaults.
@MainActor @Observable
final class SettingsStore {
    enum Key {
        static let standard = "standard"
        static let measurementUnits = "measurementUnits"
        static let appearance = "appearance"
        static let hasSeenNotice = "hasSeenNotice"
        static let heightCm = "heightCm"
        static let weightKg = "weightKg"
        static let bestWeightKg = "bestWeightKg"
        static let birthDate = "birthDate"
        static let sex = "sex"
        static let bmrEquation = "bmrEquation"
        static let activityLevel = "activityLevel"
        static let dashboardSection = "dashboardSection"
        static let sharesMeasurements = "sharesMeasurements"
        static let sharesSpec = "sharesSpec"
    }

    var standard: ClassificationStandard {
        didSet { defaults.set(standard.rawValue, forKey: Key.standard) }
    }
    var units: MeasurementUnits {
        didSet { defaults.set(units.rawValue, forKey: Key.measurementUnits) }
    }
    var heightUnit: HeightUnit { units.height }
    var weightUnit: WeightUnit { units.weight }

    var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }
    var hasSeenNotice: Bool {
        didSet { defaults.set(hasSeenNotice, forKey: Key.hasSeenNotice) }
    }

    /// The user's own reference weight, in kilograms. Resetting the input keeps it.
    var bestWeightKg: Decimal? {
        didSet { setDecimal(bestWeightKg, Key.bestWeightKg) }
    }

    /// Used only for the basal metabolic rate. Resetting the input keeps it.
    var bmrProfile: BMRProfile? {
        didSet {
            defaults.set(bmrProfile?.birth.rawValue, forKey: Key.birthDate)
            defaults.set(bmrProfile?.sex.rawValue, forKey: Key.sex)
        }
    }
    var bmrEquation: BMREquation {
        didSet { defaults.set(bmrEquation.rawValue, forKey: Key.bmrEquation) }
    }
    var activityLevel: ActivityLevel {
        didSet { defaults.set(activityLevel.rawValue, forKey: Key.activityLevel) }
    }
    var dashboardSection: DashboardSection {
        didSet { defaults.set(dashboardSection.rawValue, forKey: Key.dashboardSection) }
    }
    /// Whether a shared picture shows height and weight. Off until the user turns it on.
    var sharesMeasurements: Bool {
        didSet { defaults.set(sharesMeasurements, forKey: Key.sharesMeasurements) }
    }
    /// Whether a shared picture shows the spec. Separate and off at first, because the spec and the BMI
    /// together give away height and weight.
    var sharesSpec: Bool {
        didSet { defaults.set(sharesSpec, forKey: Key.sharesSpec) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard, locale: Locale = .current) {
        func stored<Value: RawRepresentable<String>>(_ key: String) -> Value? {
            defaults.string(forKey: key).flatMap { Value(rawValue: $0) }
        }
        let storedStandard: ClassificationStandard? = stored(Key.standard)
        let standard = storedStandard
            ?? .initial(forLanguageCode: locale.language.languageCode?.identifier)

        let storedEquation: BMREquation? = stored(Key.bmrEquation)
        let equation = storedEquation
            ?? .initial(forLanguageCode: locale.language.languageCode?.identifier)
        let birth: BirthDate? = stored(Key.birthDate)
        let sex: Sex? = stored(Key.sex)

        self.defaults = defaults
        self.standard = standard
        // Older versions saved only the units the user changed. Height wins if both disagree.
        if let saved: MeasurementUnits = stored(Key.measurementUnits) {
            units = saved
        } else if let height: HeightUnit = stored("heightUnit") {
            units = height == .centimeters ? .metric : .imperial
        } else if let weight: WeightUnit = stored("weightUnit") {
            units = weight == .kilograms ? .metric : .imperial
        } else {
            units = locale.measurementSystem == .us ? .imperial : .metric
        }
        appearance = stored(Key.appearance) ?? .system
        hasSeenNotice = defaults.bool(forKey: Key.hasSeenNotice)
        bestWeightKg = Self.decimal(defaults.string(forKey: Key.bestWeightKg))
            .flatMap { BodyMeasurement.weightRangeKg.contains($0) ? $0 : nil }

        bmrEquation = equation
        activityLevel = stored(Key.activityLevel) ?? .moderate
        dashboardSection = stored(Key.dashboardSection) ?? .weight
        sharesMeasurements = defaults.bool(forKey: Key.sharesMeasurements)
        sharesSpec = defaults.bool(forKey: Key.sharesSpec)
        bmrProfile = birth.flatMap { birth in sex.map { BMRProfile(birth: birth, sex: $0) } }

        // Fix the first-launch choices, so a later language change does not alter them.
        if storedStandard == nil { defaults.set(standard.rawValue, forKey: Key.standard) }
        if storedEquation == nil { defaults.set(equation.rawValue, forKey: Key.bmrEquation) }
    }

    var savedHeightCm: Decimal? {
        get { Self.decimal(defaults.string(forKey: Key.heightCm)) }
        set { setDecimal(newValue, Key.heightCm) }
    }

    var savedWeightKg: Decimal? {
        get { Self.decimal(defaults.string(forKey: Key.weightKg)) }
        set { setDecimal(newValue, Key.weightKg) }
    }

    private static let posix = Locale(identifier: "en_US_POSIX")

    private static func decimal(_ text: String?) -> Decimal? {
        text.flatMap { Decimal(string: $0, locale: posix) }
    }

    private func setDecimal(_ value: Decimal?, _ key: String) {
        if var value {
            defaults.set(NSDecimalString(&value, Self.posix), forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }
}
