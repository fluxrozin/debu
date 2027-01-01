import BodyMetrics
import CoreGraphics
import Foundation
import Testing

@testable import Irohakari

@Suite struct GaugeTests {
    private let english = Locale(identifier: "en_US")

    private func reading(
        _ height: Decimal, _ weight: Decimal, _ standard: ClassificationStandard
    ) throws -> GaugeReading {
        let measurement = try #require(BodyMeasurement(heightCm: height, weightKg: weight))
        return GaugeReading(measurement: measurement, standard: standard, locale: english)
    }

    @Test func readingFollowsStandard() throws {
        let jasso = try reading(170, 80, .jasso)
        let who = try reading(170, 80, .who)
        #expect(jasso.bmiText == "27.7")
        #expect(jasso.category == .jassoObese1)
        #expect(who.category == .whoOverweight)
        #expect(jasso.degrees == who.degrees)
        #expect(!jasso.isOutsideGauge)
    }

    /// At 200 cm, BMI is weight / 4.
    @Test func outsideGauge() throws {
        let above = try reading(200, 200, .who)
        #expect(above.bmiText == "50.0")
        #expect(above.degrees == 180)
        #expect(above.isOutsideGauge)
        #expect(try !reading(200, 180, .who).isOutsideGauge)
        #expect(try !reading(200, 48, .who).isOutsideGauge)
        #expect(try reading(200, 47, .who).isOutsideGauge)
    }

    /// The needle must point into the segment of the category that is displayed.
    @Test(arguments: ClassificationStandard.allCases)
    func needleMatchesSegment(standard: ClassificationStandard) throws {
        for weight in 50...178 {
            let reading = try reading(200, Decimal(weight), standard)
            let segment = try #require(standard.segments.first { $0.category == reading.category })
            let start = segment.lowerBound.map { GaugeScale.degrees(for: $0) } ?? 0
            let end = segment.upperBound.map { GaugeScale.degrees(for: $0) } ?? 180
            #expect(reading.degrees >= start && reading.degrees < end)
        }
    }

    @Test func geometryRunsLeftToRight() {
        let geometry = GaugeGeometry(size: CGSize(width: 200, height: 110))
        let left = geometry.point(degrees: 0, radius: 50)
        let top = geometry.point(degrees: 90, radius: 50)
        let right = geometry.point(degrees: 180, radius: 50)
        #expect(abs(left.x - 50) < 0.001 && abs(left.y - 100) < 0.001)
        #expect(abs(top.x - 100) < 0.001 && abs(top.y - 50) < 0.001)
        #expect(abs(right.x - 150) < 0.001 && abs(right.y - 100) < 0.001)
    }

    @Test(arguments: ["en", "ja"])
    func namesAreLocalized(language: String) throws {
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))
        let keys = BMICategory.allCases.map(\.localizationKey)
            + ClassificationStandard.allCases.map(\.localizationKey)
            + ["gauge.outside", "gauge.empty", "BMI %@, %@, %@", "%@, %@"]
        for key in keys {
            #expect(bundle.localizedString(forKey: key, value: "missing", table: nil) != "missing", "\(key)")
        }
    }
}
