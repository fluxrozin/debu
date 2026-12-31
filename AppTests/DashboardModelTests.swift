import BodyMetrics
import Foundation
import Testing

@testable import DEBU

@MainActor
@Suite struct DashboardModelTests {
    private let defaults: UserDefaults
    private let japan = Locale(identifier: "ja_JP")
    private let us = Locale(identifier: "en_US")

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "tests-\(UUID().uuidString)"))
    }

    private func makeModel(_ locale: Locale) -> DashboardModel {
        DashboardModel(settings: SettingsStore(defaults: defaults, locale: locale), locale: locale)
    }

    @Test func firstLaunchDefaults() {
        let settings = SettingsStore(defaults: defaults, locale: japan)
        #expect(settings.standard == .jasso)
        #expect(settings.heightUnit == .centimeters)
        #expect(settings.weightUnit == .kilograms)
        #expect(settings.showsNonMedicalReferences)
        #expect(!settings.hasSeenNotice)
        #expect(makeModel(japan).measurement == nil)
    }

    @Test func usDefaults() {
        let settings = SettingsStore(defaults: defaults, locale: us)
        #expect(settings.standard == .who)
        #expect(settings.heightUnit == .feetInches)
        #expect(settings.weightUnit == .pounds)
    }

    @Test func languageChangeKeepsStandard() {
        _ = SettingsStore(defaults: defaults, locale: japan)
        #expect(SettingsStore(defaults: defaults, locale: us).standard == .jasso)
    }

    @Test func inputAndSettingsSurviveRelaunch() {
        let model = makeModel(japan)
        model.editCentimeters("170.25")
        model.editWeight("65.2")
        model.settings.standard = .who
        model.settings.appearance = .dark
        model.settings.showsNonMedicalReferences = false
        model.settings.hasSeenNotice = true

        let relaunched = makeModel(japan)
        #expect(relaunched.measurement == model.measurement)
        #expect(relaunched.measurement?.heightCm == Decimal(17_025) / 100)
        #expect(relaunched.weightText == "65.2")
        #expect(relaunched.settings.standard == .who)
        #expect(relaunched.settings.appearance == .dark)
        #expect(!relaunched.settings.showsNonMedicalReferences)
        #expect(relaunched.settings.hasSeenNotice)
    }

    @Test func unitRoundTripsDoNotDrift() throws {
        let model = makeModel(japan)
        model.editCentimeters("170.25")
        model.editWeight("65.27")
        let original = try #require(model.measurement)
        for _ in 1...100 {
            model.setHeightUnit(.feetInches)
            model.setWeightUnit(.pounds)
            // Focus changes write the displayed text back.
            model.editFeet(model.feetText)
            model.editInches(model.inchesText)
            model.editWeight(model.weightText)
            model.setHeightUnit(.centimeters)
            model.setWeightUnit(.kilograms)
            model.editCentimeters(model.centimetersText)
        }
        #expect(model.measurement == original)
    }

    @Test func imperialInputMatchesMetric() {
        let model = makeModel(us)
        model.editFeet("6")
        model.editInches("0")
        model.editWeight("150")
        #expect(model.measurement?.heightCm == Decimal(18_288) / 100)
        #expect(model.measurement?.weightKg == Decimal(680_388_555) / 10_000_000)
    }

    @Test(arguments: ["", "0", "-65", "abc", "19.9", "300.1"])
    func invalidWeightHidesResults(text: String) {
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.editWeight("65")
        #expect(model.measurement != nil)
        model.editWeight(text)
        #expect(model.measurement == nil)
    }

    /// The limits quoted in the error messages must themselves be accepted.
    @Test func quotedLimitsAreValid() {
        let model = makeModel(us)
        for (feet, inches, pounds) in [("3", "3.4", "44.1"), ("8", "2.4", "661.3")] {
            model.editFeet(feet)
            model.editInches(inches)
            model.editWeight(pounds)
            #expect(model.measurement != nil, "\(feet) ft \(inches) in, \(pounds) lb")
        }
    }

    @Test func resetClearsInputButKeepsSettings() {
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.editWeight("65")
        model.settings.standard = .who
        model.reset()
        #expect(model.measurement == nil)
        #expect(model.centimetersText.isEmpty && model.weightText.isEmpty)
        let relaunched = makeModel(japan)
        #expect(relaunched.measurement == nil)
        #expect(relaunched.settings.standard == .who)
    }

    @Test(arguments: ["en", "ja"])
    func namesAreLocalized(language: String) throws {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        let keys = WeightReferenceCatalog.all.flatMap { [$0.localizationKey, $0.noteLocalizationKey] }
            + ClassificationStandard.allCases.map(\.shortLocalizationKey)
            + Appearance.allCases.map(\.localizationKey)
            + HeightUnit.allCases.map { "error.range.\($0.rawValue)" }
            + WeightUnit.allCases.map { "error.range.\($0.rawValue)" }
        for key in keys {
            #expect(bundle.localizedString(forKey: key, value: "missing", table: nil) != "missing", "\(key)")
        }
    }
}
