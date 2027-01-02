import Foundation
import Testing

@testable import BodyMetrics

private let english = Locale(identifier: "en_US")
private let formatter = DisplayFormatter(locale: english)
private let validator = InputValidator(locale: english)

private func dec(_ text: String) -> Decimal {
    Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))!
}

private func body(_ height: String, _ weight: String) throws -> BodyMeasurement {
    try #require(BodyMeasurement(heightCm: dec(height), weightKg: dec(weight)))
}

@Suite struct BMITests {
    @Test(arguments: [
        ("170", "50", "17.3", BMICategory.jassoUnderweight, BMICategory.whoMildThinness, 120),
        ("170", "65", "22.5", .jassoNormal, .whoNormal, 105),
        ("170", "80", "27.7", .jassoObese1, .whoOverweight, 90),
        ("180", "78", "24.1", .jassoNormal, .whoNormal, 102),
    ])
    func requirementSamples(
        height: String, weight: String, bmi: String, jasso: BMICategory, who: BMICategory, spec: Int
    ) throws {
        let measurement = try body(height, weight)
        let band = BMIEngine.band(for: measurement)
        #expect(formatter.bmi(for: measurement) == bmi)
        #expect(ClassificationStandard.jasso.category(for: band) == jasso)
        #expect(ClassificationStandard.who.category(for: band) == who)
        #expect(SpecCalculator.spec(for: measurement) == spec)
    }

    /// At 200 cm, BMI is weight / 4.
    @Test(arguments: [
        ("64", BMIBand.from16, BMICategory.jassoUnderweight, BMICategory.whoModerateThinness),
        ("68", .from17, .jassoUnderweight, .whoMildThinness),
        ("74", .from18_5, .jassoNormal, .whoNormal),
        ("100", .from25, .jassoObese1, .whoOverweight),
        ("120", .from30, .jassoObese2, .whoObese1),
        ("140", .from35, .jassoObese3, .whoObese2),
        ("160", .from40, .jassoObese4, .whoObese3),
    ])
    func boundaries(weight: String, band: BMIBand, jasso: BMICategory, who: BMICategory) throws {
        let exact = try body("200", weight)
        let justBelow = try #require(BodyMeasurement(heightCm: 200, weightKg: dec(weight) - dec("0.01")))
        let justAbove = try #require(BodyMeasurement(heightCm: 200, weightKg: dec(weight) + dec("0.01")))
        #expect(BMIEngine.band(for: exact) == band)
        #expect(BMIEngine.band(for: justAbove) == band)
        #expect(BMIEngine.band(for: justBelow).rawValue == band.rawValue - 1)
        #expect(ClassificationStandard.jasso.category(for: band) == jasso)
        #expect(ClassificationStandard.who.category(for: band) == who)
    }

    /// These land below the boundary when computed with Double.
    @Test(arguments: [
        ("160", "64", BMIBand.from25), ("160", "76.8", .from30), ("160", "89.6", .from35),
    ])
    func floatingPointRegressions(height: String, weight: String, band: BMIBand) throws {
        #expect(BMIEngine.band(for: try body(height, weight)) == band)
    }

    @Test(arguments: [
        ("99.76", "24.9"), ("99.84", "24.96"), ("99.984", "24.99"), ("100", "25.0"), ("100.16", "25.0"),
    ])
    func displayNeverContradictsBand(weight: String, expected: String) throws {
        #expect(formatter.bmi(for: try body("200", weight)) == expected)
    }

    @Test func segments() {
        let jasso = ClassificationStandard.jasso.segments
        let who = ClassificationStandard.who.segments
        #expect(jasso.count == 6)
        #expect(who.count == 8)
        #expect(jasso[0] == BMISegment(category: .jassoUnderweight, lowerBound: nil, upperBound: dec("18.5")))
        for segments in [jasso, who] {
            #expect(segments.last?.upperBound == nil)
            for (left, right) in zip(segments, segments.dropFirst()) {
                #expect(left.upperBound == right.lowerBound)
            }
        }
    }

    @Test func initialStandard() {
        #expect(ClassificationStandard.initial(forLanguageCode: "ja") == .jasso)
        #expect(ClassificationStandard.initial(forLanguageCode: "en") == .who)
        #expect(ClassificationStandard.initial(forLanguageCode: nil) == .who)
    }
}

@Suite struct SpecAndReferenceTests {
    @Test(arguments: [
        ("170.5", "65.2", 105), ("140.2", "30.2", 110), ("100", "100.5", 0), ("100", "150.7", -50),
    ])
    func spec(height: String, weight: String, expected: Int) throws {
        #expect(SpecCalculator.spec(for: try body(height, weight)) == expected)
    }

    @Test func referenceWeightsAt170cm() {
        let weights = WeightReferenceCatalog.all.map { formatter.oneDecimal($0.weightKg(heightCm: 170)) }
        #expect(weights == ["72.3", "63.6", "57.8", "53.5", "52.0", "49.1"])
    }

    @Test func catalog() {
        let all = WeightReferenceCatalog.all
        #expect(all.map(\.id) == WeightReference.ID.allCases)
        #expect(all.filter { $0.kind == .nonMedical }.map(\.id) == [.beauty, .cinderella, .model])
    }

    /// At 170 cm, a BMI of 1 is 2.89 kg. Each pair is the lowest matching weight and the one just below it.
    @Test(arguments: [
        ("63.58", nil),
        ("59.245", nil), ("59.24", .beauty), ("56.355", .beauty), ("56.35", nil),
        ("53.465", nil), ("53.46", .cinderella), ("50.575", .cinderella),
        ("50.57", .model), ("47.685", .model), ("47.68", nil), ("72.25", nil),
    ] as [(String, WeightReference.ID?)])
    func matchingNonMedicalReference(weight: String, expected: WeightReference.ID?) throws {
        #expect(WeightReferenceCatalog.nonMedical(matching: try body("170", weight))?.id == expected)
    }

    /// The badge never contradicts the category shown above it.
    @Test(arguments: ClassificationStandard.allCases)
    func matchingReferenceAgreesWithTheCategory(standard: ClassificationStandard) throws {
        for tenths in 400...800 {
            let measurement = try #require(BodyMeasurement(heightCm: 170, weightKg: Decimal(tenths) / 10))
            guard let id = WeightReferenceCatalog.nonMedical(matching: measurement)?.id else { continue }
            let isNormal = BMIEngine.band(for: measurement) == .from18_5
            #expect(isNormal == (id == .beauty))
            #expect([.jassoNormal, .whoNormal].contains(standard.category(for: measurement)) == isNormal)
        }
    }
}

@Suite struct UnitTests {
    @Test func exactConversions() {
        #expect(UnitConverter.kilograms(fromPounds: 150) == dec("68.0388555"))
    }

    @Test func inchesCarryIntoFeet() {
        // 5 ft 11.96 in
        #expect(UnitConverter.displayFeetInches(fromCentimeters: dec("182.7784")) == FeetInches(feet: 6, inches: 0))
    }

    @Test func displayedImperialValues() {
        #expect(UnitConverter.displayFeetInches(fromCentimeters: 170) == FeetInches(feet: 5, inches: dec("6.9")))
        #expect(formatter.oneDecimal(UnitConverter.pounds(fromKilograms: 65)) == "143.3")
    }
}

@Suite struct InputTests {
    @Test(arguments: ["", "  "])
    func empty(text: String) { #expect(validator.heightCentimeters(text) == .empty) }

    @Test(arguments: ["abc", "170abc", "NaN", "inf", "1.7.0", ".", "-", "170,5", "1e2", "五", "1234567890123"])
    func invalid(text: String) { #expect(validator.heightCentimeters(text) == .invalid) }

    @Test(arguments: ["0", "-170", "1", "99.9", "250.1"])
    func heightOutOfRange(text: String) {
        #expect(validator.heightCentimeters(text) == .outOfRange(dec(text)))
    }

    @Test func rangeEdges() {
        #expect(validator.heightCentimeters("100") == .valid(100))
        #expect(validator.heightCentimeters("250") == .valid(250))
        #expect(validator.weightKilograms("20") == .valid(20))
        #expect(validator.weightKilograms("300") == .valid(300))
        #expect(validator.weightKilograms("19.9") == .outOfRange(dec("19.9")))
        #expect(validator.weightKilograms("300.1") == .outOfRange(dec("300.1")))
        #expect(BodyMeasurement(heightCm: 0, weightKg: 65) == nil)
    }

    @Test func localizedNumbers() {
        #expect(validator.heightCentimeters("１７０．５") == .valid(dec("170.5")))
        #expect(validator.heightCentimeters("170.") == .valid(170))
        let german = Locale(identifier: "de_DE")
        #expect(InputValidator(locale: german).heightCentimeters("170,5") == .valid(dec("170.5")))
        #expect(DisplayFormatter(locale: german).oneDecimal(dec("65.25")) == "65,3")
    }

    @Test func imperial() {
        #expect(validator.height(feet: "5", inches: "7") == .valid(dec("170.18")))
        #expect(validator.height(feet: "6", inches: "") == .valid(dec("182.88")))
        #expect(validator.height(feet: "", inches: "7") == .empty)
        #expect(validator.height(feet: "5", inches: "12") == .invalid)
        #expect(validator.height(feet: "5.5", inches: "0") == .invalid)
        #expect(validator.height(feet: "2", inches: "0") == .outOfRange(dec("60.96")))
        #expect(validator.weightPounds("150") == .valid(dec("68.0388555")))
        #expect(validator.weight(bmi: "21", heightCm: 170) == .valid(dec("60.69")))
        #expect(validator.weight(bmi: "2", heightCm: 170) == .outOfRange(dec("5.78")))
        #expect(validator.weight(bmi: "abc", heightCm: 170) == .invalid)
    }
}

@Suite struct GaugeTests {
    @Test(arguments: [
        ("12", 0.0), ("16", 21.82), ("17", 27.27), ("18.5", 35.45), ("25", 70.91),
        ("30", 98.18), ("35", 125.45), ("40", 152.73), ("45", 180.0), ("5", 0.0), ("60", 180.0),
    ])
    func degrees(bmi: String, expected: Double) {
        #expect(abs(GaugeScale.degrees(for: dec(bmi)) - expected) < 0.01)
    }

    @Test func position() {
        #expect(GaugeScale.position(of: dec("11.99")) == .below)
        #expect(GaugeScale.position(of: 12) == .inside)
        #expect(GaugeScale.position(of: 45) == .inside)
        #expect(GaugeScale.position(of: dec("45.01")) == .above)
    }
}
