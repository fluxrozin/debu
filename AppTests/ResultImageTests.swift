import BodyMetrics
import Foundation
import SwiftUI
import Testing

@testable import Irohakari

@MainActor @Suite struct ResultImageTests {
    @Test func previewFitsTheSheetAndKeepsTheImageProportions() {
        // A short sheet limits the height, while a tall one limits the width.
        let image = CGSize(width: 360, height: 450)
        let compact = SharePreviewLayout.size(for: image, in: CGSize(width: 375, height: 500))
        #expect(compact == CGSize(width: 200, height: 250))
        let tall = SharePreviewLayout.size(for: image, in: CGSize(width: 368, height: 850))
        #expect(tall == CGSize(width: 320, height: 400))
        #expect(SharePreviewLayout.size(for: image, in: .zero) == .zero)
    }

    /// The pictures are attached so that CI exports them for review.
    @Test(arguments: [
        ("ja", Decimal(65), ClassificationStandard.jasso, ColorScheme.light),
        ("en", Decimal(65), ClassificationStandard.who, ColorScheme.dark),
        ("en", Decimal(200), ClassificationStandard.who, ColorScheme.light),
        ("ja", Decimal(58), ClassificationStandard.jasso, ColorScheme.dark),
        ("ja", Decimal(52), ClassificationStandard.jasso, ColorScheme.light),
        ("en", Decimal(49), ClassificationStandard.who, ColorScheme.dark),
    ])
    func rendersPNG(language: String, weight: Decimal, standard: ClassificationStandard, scheme: ColorScheme) throws {
        let locale = Locale(identifier: language == "ja" ? "ja_JP" : "en_US")
        let suite = "ResultImageTests-\(language)-\(weight)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = DashboardModel(settings: SettingsStore(defaults: defaults, locale: locale), locale: locale)
        #expect(model.heightDescription == nil && model.weightDescription == nil)
        model.setUnits(.metric)
        model.editCentimeters("170")
        model.editWeight("\(weight)")
        if language == "en" {
            model.setUnits(.imperial)
            #expect(model.heightDescription == "5 ft 6.9 in")
        } else {
            #expect(model.heightDescription == "170.0 cm" && model.weightDescription == "\(weight).0 kg")
        }
        let measurement = try #require(model.measurement)
        let beauty = WeightReferenceCatalog.nonMedical(matching: measurement)
        let image = ResultImage(
            reading: GaugeReading(measurement: measurement, standard: standard, locale: locale),
            standard: standard, height: try #require(model.heightDescription),
            weight: try #require(model.weightDescription), spec: SpecCalculator.spec(for: measurement),
            beauty: beauty, locale: locale, colorScheme: scheme)
        // Without height, weight and the spec the picture is shorter.
        let short = ResultImage(
            reading: image.reading, standard: standard, height: nil, weight: nil, spec: nil, beauty: beauty,
            locale: locale, colorScheme: scheme)
        let measured = ResultImage(
            reading: image.reading, standard: standard, height: image.height, weight: image.weight,
            spec: nil, beauty: beauty, locale: locale, colorScheme: scheme)
        let plain = ResultImage(
            reading: image.reading, standard: standard, height: nil, weight: nil, spec: nil, beauty: nil,
            locale: locale, colorScheme: scheme)
        let shortData = try short.png()
        let plainHeight = try #require(UIImage(data: try plain.png())).size.height
        let shortSize = try #require(UIImage(data: shortData)).size
        let measuredSize = try #require(UIImage(data: try measured.png())).size
        #expect(beauty == nil ? shortSize.height == plainHeight : shortSize.height > plainHeight + 90)
        // At a fixed PNG width, enabling measurements adds a row. The spec adds
        // another row unless it can share one with an existing badge.
        #expect(shortSize.width == 1080)
        #expect(measuredSize.width == shortSize.width)
        #expect(measuredSize.height > shortSize.height + 200)
        Attachment.record(shortData, named: "36-result-short-\(language)-\(weight)_0.png")
        let data = try image.png()
        let picture = try #require(UIImage(data: data))
        #expect(picture.size.width == 1080)
        #expect(beauty == nil ? picture.size.height > measuredSize.height : picture.size.height >= measuredSize.height)
        Attachment.record(data, named: "35-result-\(language)-\(weight)_0.png")
    }
}
