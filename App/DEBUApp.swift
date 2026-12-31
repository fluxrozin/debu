import BodyMetrics
import SwiftUI

@main
struct DEBUApp: App {
    private var standard = ClassificationStandard.initial(
        forLanguageCode: Locale.current.language.languageCode?.identifier
    )
    private var measurement: BodyMeasurement?

    init() {
        #if DEBUG
            // For screenshots: -sampleStandard who -sampleHeight 170 -sampleWeight 65
            let defaults = UserDefaults.standard
            if let name = defaults.string(forKey: "sampleStandard") {
                standard = ClassificationStandard(rawValue: name) ?? standard
            }
            if let height = defaults.string(forKey: "sampleHeight").flatMap({ Decimal(string: $0) }),
                let weight = defaults.string(forKey: "sampleWeight").flatMap({ Decimal(string: $0) })
            {
                measurement = BodyMeasurement(heightCm: height, weightKg: weight)
            }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            DashboardView(measurement: measurement, standard: standard)
        }
    }
}
