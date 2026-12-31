import BodyMetrics
import SwiftUI

extension BMICategory {
    var localizationKey: String { "category.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}

extension ClassificationStandard {
    var localizationKey: String { "standard.\(rawValue)" }
    var name: LocalizedStringKey { LocalizedStringKey(localizationKey) }
}
