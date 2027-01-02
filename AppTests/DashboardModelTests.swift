import BodyMetrics
import Foundation
import Testing

@testable import Irohakari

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
        #expect(!settings.hasSeenNotice)
        #expect(makeModel(japan).measurement == nil)
    }

    @Test func usDefaults() {
        let settings = SettingsStore(defaults: defaults, locale: us)
        #expect(settings.standard == .who)
        #expect(settings.heightUnit == .feetInches)
        #expect(settings.weightUnit == .pounds)
    }

    @Test func legacyMixedUnitsFollowHeight() {
        defaults.set("feetInches", forKey: "heightUnit")
        defaults.set("kilograms", forKey: "weightUnit")
        defaults.set("170", forKey: "heightCm")
        defaults.set("65", forKey: "weightKg")
        let model = makeModel(japan)
        #expect(model.input.feetText == "5" && model.input.inchesText == "6.9")
        #expect(model.input.weightText == "143.3")
    }

    @Test func legacyWeightAloneSelectsBothUnits() {
        defaults.set("kilograms", forKey: "weightUnit")
        let settings = makeModel(us).settings
        #expect(settings.heightUnit == .centimeters)
        #expect(settings.weightUnit == .kilograms)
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
        model.settings.hasSeenNotice = true

        let relaunched = makeModel(japan)
        #expect(relaunched.measurement == model.measurement)
        #expect(relaunched.measurement?.heightCm == Decimal(17_025) / 100)
        #expect(relaunched.input.weightText == "65.2")
        #expect(relaunched.settings.standard == .who)
        #expect(relaunched.settings.appearance == .dark)
        #expect(relaunched.settings.hasSeenNotice)
    }

    @Test func switchingUnitsConvertsBothFieldsAndSurvivesRelaunch() {
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.editWeight("65")
        model.setUnits(.imperial)
        #expect(model.input.feetText == "5" && model.input.inchesText == "6.9")
        #expect(model.input.weightText == "143.3")

        let relaunched = makeModel(japan)
        #expect(relaunched.heightDescription == "5 ft 6.9 in")
        #expect(relaunched.weightDescription == "143.3 lb")
        relaunched.setUnits(.metric)
        #expect(relaunched.input.centimetersText == "170.0")
        #expect(relaunched.input.weightText == "65.0")
    }

    @Test func unitRoundTripsDoNotDrift() throws {
        let model = makeModel(japan)
        model.editCentimeters("170.25")
        model.editWeight("65.27")
        let original = try #require(model.measurement)
        for _ in 1...100 {
            model.setUnits(.imperial)
            // Focus changes write the displayed text back.
            model.editFeet(model.input.feetText)
            model.editInches(model.input.inchesText)
            model.editWeight(model.input.weightText)
            model.setUnits(.metric)
            model.editCentimeters(model.input.centimetersText)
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
        #expect(model.input.centimetersText.isEmpty && model.input.weightText.isEmpty)
        let relaunched = makeModel(japan)
        #expect(relaunched.measurement == nil)
        #expect(relaunched.settings.standard == .who)
    }

    @Test func bestWeightSurvivesRelaunchAndReset() throws {
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.editWeight("65")
        #expect(model.settings.bestWeightKg == nil && BestWeightDraft(model: model).weightText.isEmpty)
        model.settings.bestWeightKg = 60
        model.reset()

        let relaunched = makeModel(japan)
        #expect(relaunched.settings.bestWeightKg == 60)
        #expect(BestWeightDraft(model: relaunched).weightText == "60.0")
        #expect(relaunched.measurement(weightKg: 60) == nil)
        relaunched.editCentimeters("170")
        let best = try #require(relaunched.measurement(weightKg: 60))
        #expect(relaunched.settings.standard.category(for: best) == .jassoNormal)

        relaunched.settings.bestWeightKg = nil
        #expect(makeModel(japan).settings.bestWeightKg == nil)
    }

    @Test func comparisonIsOrderedByWeight() {
        let model = makeModel(japan)
        let catalog = ["normalUpperBoundary", "standard", "beauty", "normalLowerBoundary", "cinderella", "model"]
        var order: [String] { model.comparisonItems.map(\.id) }
        #expect(order == ["current"] + catalog)

        // At 170 cm: 72.25, 63.58, 57.8, 53.465, 52.02 and 49.13 kg.
        model.editCentimeters("170")
        #expect(order == ["current"] + catalog)
        model.settings.bestWeightKg = 60
        model.editWeight("65")
        #expect(order == [
            "normalUpperBoundary", "current", "standard", "best", "beauty", "normalLowerBoundary", "cinderella", "model",
        ])
        model.editWeight("80")
        #expect(order.first == "current")
        model.editWeight("45")
        #expect(order.last == "current")
        // Equal weights: the user's own values come first.
        model.editWeight("57.8")
        model.settings.bestWeightKg = Decimal(578) / 10
        #expect(order[2...4] == ["current", "best", "beauty"])
    }

    @Test func legacyPreferenceCannotHideBeautyReferences() {
        defaults.set(false, forKey: "showsNonMedicalReferences")
        let model = makeModel(japan)
        model.editCentimeters("170")
        let ids = model.comparisonItems.map(\.id)
        #expect(ids.contains("beauty"))
        #expect(ids.contains("cinderella"))
        #expect(ids.contains("model"))
    }

    @Test func bestWeightFollowsTheUnit() {
        let model = makeModel(us)
        #expect(model.parseWeight("150") == .valid(Decimal(680_388_555) / 10_000_000))
        model.settings.bestWeightKg = Decimal(680_388_555) / 10_000_000
        #expect(BestWeightDraft(model: model).weightText == "150.0")
        model.setUnits(.metric)
        #expect(BestWeightDraft(model: model).weightText == "68.0")
    }

    @Test func bestWeightFieldsFollowEachOther() {
        let model = makeModel(japan)
        model.editCentimeters("170")
        var draft = BestWeightDraft(model: model)
        #expect(!draft.canSave && !draft.isEdited)
        draft.editBMI("21")
        #expect(draft.weightText == "60.7" && draft.isEdited)
        draft.save()
        // Stored without rounding, so the BMI stays exactly as typed.
        #expect(model.settings.bestWeightKg == Decimal(6069) / 100)
        #expect(BestWeightDraft(model: model).bmiText == "21.0")

        draft.editWeight("60")
        #expect(draft.bmiText == "20.8")
        draft.editWeight("")
        #expect(draft.bmiText.isEmpty && !draft.canSave)
        draft.editBMI("2")
        #expect(draft.weightText.isEmpty && !draft.canSave)
    }

    @Test func reopeningWithoutEditingKeepsPrecision() {
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.settings.bestWeightKg = Decimal(6069) / 100
        var draft = BestWeightDraft(model: model)
        draft.editWeight(draft.weightText)
        draft.editBMI(draft.bmiText)
        #expect(!draft.isEdited)
        draft.save()
        #expect(model.settings.bestWeightKg == Decimal(6069) / 100)
    }

    @Test func bmrStates() throws {
        let now = Date(timeIntervalSince1970: 1_798_761_600)  // 2027-01-01
        let model = makeModel(japan)
        #expect(model.bmr(at: now) == .noProfile)
        model.settings.bmrProfile = BMRProfile(birth: try #require(BirthDate(year: 1996, month: 5, day: 20)), sex: .male)
        #expect(model.bmr(at: now) == .noMeasurement(age: 30))
        model.editCentimeters("170")
        model.editWeight("65")
        #expect(model.bmr(at: now) == .value(kilocalories: 1497, age: 30))
        model.settings.bmrEquation = .mifflin
        #expect(model.bmr(at: now) == .value(kilocalories: 1568, age: 30))

        // Kept after a relaunch and a reset.
        model.reset()
        let relaunched = makeModel(japan)
        #expect(relaunched.settings.bmrProfile == model.settings.bmrProfile)
        #expect(relaunched.settings.bmrEquation == .mifflin)

        relaunched.settings.bmrProfile?.birth = try #require(BirthDate(year: 2010, month: 5, day: 20))
        #expect(relaunched.bmr(at: now) == .outOfRange(age: 16))
        relaunched.settings.bmrProfile = nil
        #expect(makeModel(japan).settings.bmrProfile == nil)
    }

    @Test func energyFollowsActivityAndAge() throws {
        let now = Date(timeIntervalSince1970: 1_798_761_600)  // 2027-01-01
        let model = makeModel(japan)
        model.editCentimeters("170")
        model.editWeight("65")
        #expect(model.energy(at: now) == nil)
        model.settings.bmrProfile = BMRProfile(
            birth: try #require(BirthDate(year: 1996, month: 5, day: 20)), sex: .male)
        var energy = try #require(model.energy(at: now))
        #expect(energy.selected == .init(level: .moderate, factor: "1.75", kilocalories: 2620))
        #expect(energy.others.map(\.kilocalories) == [2250, 2990])

        model.settings.activityLevel = .high
        #expect(makeModel(japan).energy(at: now)?.selected.kilocalories == 2990)

        // Age 76: no high level. The choice itself is kept.
        model.settings.bmrProfile?.birth = try #require(BirthDate(year: 1950, month: 5, day: 20))
        energy = try #require(model.energy(at: now))
        #expect(energy.selected.level == .moderate && energy.others.map(\.level) == [.low])
        #expect(model.settings.activityLevel == .high)

        model.reset()
        #expect(model.energy(at: now) == nil)
    }

    @Test func bmrEquationFollowsTheFirstLanguage() {
        #expect(SettingsStore(defaults: defaults, locale: us).bmrEquation == .mifflin)
        #expect(SettingsStore(defaults: defaults, locale: japan).bmrEquation == .mifflin)
    }

    @Test func heightAndWeightAreSharedOnlyWhenChosen() {
        let model = makeModel(japan)
        #expect(!model.settings.sharesMeasurements)
        model.settings.sharesMeasurements = true
        #expect(makeModel(japan).settings.sharesMeasurements)
    }

    /// The spec and the BMI give away height and weight, so the other switch must not turn it on.
    @Test func specIsSharedOnlyWhenChosen() {
        let model = makeModel(japan)
        model.settings.sharesMeasurements = true
        #expect(!model.settings.sharesSpec && !makeModel(japan).settings.sharesSpec)
        model.settings.sharesSpec = true
        #expect(makeModel(japan).settings.sharesSpec)
    }

    @Test func profileDraft() throws {
        let now = Date(timeIntervalSince1970: 1_798_761_600)
        var draft = ProfileDraft(profile: nil, activity: .high)
        #expect(!draft.isEdited)
        draft.sex = .female
        #expect(draft.isEdited)
        // The starting date is not an answer.
        #expect(draft.age(at: now) == nil && draft.profile(at: now) == nil)
        let shown = draft.date
        draft.date = shown
        #expect(draft.profile(at: now) == nil)
        let birth = try #require(BirthDate(year: 1985, month: 5, day: 20))
        draft.date = try #require(birth.date())
        #expect(draft.age(at: now) == 41)
        let profile = BMRProfile(birth: birth, sex: .female)
        #expect(draft.profile(at: now) == profile)
        var saved = ProfileDraft(profile: profile, activity: .low)
        #expect(saved.profile(at: now) == profile && !saved.isEdited)
        saved.choose(.high)
        #expect(saved.isEdited)
        #expect(ProfileDraft.range(at: now).contains(draft.date))

        #expect(draft.levels(at: now) == ActivityLevel.allCases && draft.activity(at: now) == .high)
        draft.date = try #require(BirthDate(year: 1950, month: 5, day: 20)?.date())
        #expect(draft.levels(at: now) == [.low, .moderate] && draft.activity(at: now) == .moderate)
    }

    @Test func bestWeightByBMINeedsHeight() {
        let model = makeModel(japan)
        var draft = BestWeightDraft(model: model)
        draft.editBMI("21")
        #expect(!draft.canSave)
        draft.editWeight("60")
        #expect(draft.canSave && draft.bmiText.isEmpty)
    }

    @Test func storedBestWeightOutOfRangeIsIgnored() {
        defaults.set("5", forKey: SettingsStore.Key.bestWeightKg)
        #expect(makeModel(japan).settings.bestWeightKg == nil)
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
