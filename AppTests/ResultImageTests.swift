import BodyMetrics
import Foundation
import SwiftUI
import Testing

@testable import Irohakari

@MainActor @Suite struct ResultImageTests {
    /// The pictures are attached so that CI exports them for review.
    @Test(arguments: [
        ("ja", Decimal(65), ClassificationStandard.jasso, ColorScheme.light),
        ("en", Decimal(65), ClassificationStandard.who, ColorScheme.dark),
        ("en", Decimal(200), ClassificationStandard.who, ColorScheme.light),
    ])
    func rendersPNG(language: String, weight: Decimal, standard: ClassificationStandard, scheme: ColorScheme) throws {
        let locale = Locale(identifier: language == "ja" ? "ja_JP" : "en_US")
        let suite = "ResultImageTests-\(language)-\(weight)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = DashboardModel(settings: SettingsStore(defaults: defaults, locale: locale), locale: locale)
        #expect(model.heightDescription == nil && model.weightDescription == nil)
        model.setHeightUnit(.centimeters)
        model.setWeightUnit(.kilograms)
        model.editCentimeters("170")
        model.editWeight("\(weight)")
        if language == "en" {
            model.setHeightUnit(.feetInches)
            model.setWeightUnit(.pounds)
            #expect(model.heightDescription == "5 ft 6.9 in")
        } else {
            #expect(model.heightDescription == "170.0 cm" && model.weightDescription == "65.0 kg")
        }
        let image = ResultImage(
            reading: GaugeReading(measurement: try #require(model.measurement), standard: standard, locale: locale),
            standard: standard, height: try #require(model.heightDescription),
            weight: try #require(model.weightDescription), locale: locale, colorScheme: scheme)
        // Without height and weight the picture is shorter.
        let short = ResultImage(
            reading: image.reading, standard: standard, height: nil, weight: nil, locale: locale, colorScheme: scheme)
        let shortData = try short.png()
        Attachment.record(shortData, named: "36-result-short-\(language)-\(weight)_0.png")
        let data = try image.png()
        let picture = try #require(UIImage(data: data))
        #expect(picture.size.width == 1080)
        #expect(try #require(UIImage(data: shortData)).size.height + 150 < picture.size.height)
        Attachment.record(data, named: "35-result-\(language)-\(weight)_0.png")
    }
}
