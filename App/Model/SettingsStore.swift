import BodyMetrics
import Foundation
import Observation

enum Appearance: String, CaseIterable {
    case system, light, dark
}

/// User preferences and the last valid input, kept in UserDefaults.
@MainActor @Observable
final class SettingsStore {
    enum Key {
        static let standard = "standard"
        static let heightUnit = "heightUnit"
        static let weightUnit = "weightUnit"
        static let appearance = "appearance"
        static let showsNonMedicalReferences = "showsNonMedicalReferences"
        static let hasSeenNotice = "hasSeenNotice"
        static let heightCm = "heightCm"
        static let weightKg = "weightKg"
        static let bestWeightKg = "bestWeightKg"
    }

    var standard: ClassificationStandard {
        didSet { defaults.set(standard.rawValue, forKey: Key.standard) }
    }
    var heightUnit: HeightUnit {
        didSet { defaults.set(heightUnit.rawValue, forKey: Key.heightUnit) }
    }
    var weightUnit: WeightUnit {
        didSet { defaults.set(weightUnit.rawValue, forKey: Key.weightUnit) }
    }
    var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }
    var showsNonMedicalReferences: Bool {
        didSet { defaults.set(showsNonMedicalReferences, forKey: Key.showsNonMedicalReferences) }
    }
    var hasSeenNotice: Bool {
        didSet { defaults.set(hasSeenNotice, forKey: Key.hasSeenNotice) }
    }

    /// The user's own reference weight, in kilograms. Resetting the input keeps it.
    var bestWeightKg: Decimal? {
        didSet { setDecimal(bestWeightKg, Key.bestWeightKg) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard, locale: Locale = .current) {
        func stored<Value: RawRepresentable<String>>(_ key: String) -> Value? {
            defaults.string(forKey: key).flatMap { Value(rawValue: $0) }
        }
        let isUS = locale.measurementSystem == .us
        let storedStandard: ClassificationStandard? = stored(Key.standard)
        let standard = storedStandard
            ?? .initial(forLanguageCode: locale.language.languageCode?.identifier)

        self.defaults = defaults
        self.standard = standard
        heightUnit = stored(Key.heightUnit) ?? (isUS ? .feetInches : .centimeters)
        weightUnit = stored(Key.weightUnit) ?? (isUS ? .pounds : .kilograms)
        appearance = stored(Key.appearance) ?? .system
        showsNonMedicalReferences = defaults.object(forKey: Key.showsNonMedicalReferences) == nil
            || defaults.bool(forKey: Key.showsNonMedicalReferences)
        hasSeenNotice = defaults.bool(forKey: Key.hasSeenNotice)
        bestWeightKg = Self.decimal(defaults.string(forKey: Key.bestWeightKg))
            .flatMap { BodyMeasurement.weightRangeKg.contains($0) ? $0 : nil }

        if storedStandard == nil {
            // Fix the first-launch choice, so a later language change does not alter it.
            defaults.set(standard.rawValue, forKey: Key.standard)
        }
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
