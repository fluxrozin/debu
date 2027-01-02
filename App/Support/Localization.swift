import BodyMetrics
import SwiftUI

extension BMICategory {
    var localizationKey: String { "category.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}

extension ClassificationStandard {
    var localizationKey: String { "standard.\(rawValue)" }
    var shortLocalizationKey: String { "standard.\(rawValue).short" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
    var shortName: LocalizedStringKey { LocalizedStringKey(shortLocalizationKey) }
}

extension Sex {
    var localizationKey: String { "sex.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}

extension ActivityLevel {
    var localizationKey: String { "activity.\(rawValue)" }
    var detailLocalizationKey: String { "activity.\(rawValue).detail" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
    var detail: LocalizedStringKey { LocalizedStringKey(detailLocalizationKey) }
}

extension BMREquation {
    var localizationKey: String { "bmr.equation.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}

extension WeightReference {
    var localizationKey: String { "reference.\(id.rawValue)" }
    var noteLocalizationKey: String { "reference.\(id.rawValue).note" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
    var note: LocalizedStringKey { LocalizedStringKey(noteLocalizationKey) }
}

extension Appearance {
    var localizationKey: String { "appearance.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

extension DashboardSection {
    var localizationKey: String { "section.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}

extension HeightUnit {
    var symbol: String {
        switch self {
        case .centimeters: "cm"
        case .feetInches: "ft/in"
        }
    }
}

extension WeightUnit {
    var symbol: String {
        switch self {
        case .kilograms: "kg"
        case .pounds: "lb"
        }
    }
}

extension DisplayFormatter {
    /// Without the unit symbol.
    func weight(_ kilograms: Decimal, in unit: WeightUnit) -> String {
        switch unit {
        case .kilograms: oneDecimal(kilograms)
        case .pounds: oneDecimal(UnitConverter.pounds(fromKilograms: kilograms))
        }
    }

    func weightWithUnit(_ kilograms: Decimal, in unit: WeightUnit) -> String {
        "\(weight(kilograms, in: unit)) \(unit.symbol)"
    }
}
