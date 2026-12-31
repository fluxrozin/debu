import BodyMetrics
import Foundation

/// Everything the gauge shows for one measurement, computed together so it cannot disagree.
struct GaugeReading: Equatable {
    let bmiText: String
    let category: BMICategory
    let degrees: Double
    let isOutsideGauge: Bool

    init(measurement: BodyMeasurement, standard: ClassificationStandard, locale: Locale) {
        let bmi = BMIEngine.bmi(for: measurement)
        bmiText = DisplayFormatter(locale: locale).bmi(for: measurement)
        category = standard.category(for: BMIEngine.band(for: measurement))
        degrees = GaugeScale.degrees(for: bmi)
        isOutsideGauge = GaugeScale.position(of: bmi) != .inside
    }
}
