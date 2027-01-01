import Foundation
import Testing

@testable import BodyMetrics

@Suite struct BMRTests {
    @Test(arguments: [
        // (0.0481×65 + 0.0234×170 − 0.0138×30 − 0.4235) × 1000 / 4.186 = 1497.13
        (BMREquation.ganpule, Sex.male, "170", "65", 30, 1497),
        // (0.0481×50 + 0.0234×158 − 0.0138×45 − 0.9708) × 1000 / 4.186 = 1077.496
        (.ganpule, .female, "158", "50", 45, 1077),
        // 650 + 1062.5 − 150 + 5 = 1567.5
        (.mifflin, .male, "170", "65", 30, 1568),
        // 500 + 987.5 − 225 − 161 = 1101.5
        (.mifflin, .female, "158", "50", 45, 1102),
    ])
    func examples(equation: BMREquation, sex: Sex, height: String, weight: String, age: Int, expected: Int) throws {
        let heightCm = try #require(Decimal(string: height))
        let weightKg = try #require(Decimal(string: weight))
        let measurement = try #require(BodyMeasurement(heightCm: heightCm, weightKg: weightKg))
        #expect(equation.kilocalories(for: measurement, age: age, sex: sex) == expected)
    }

    @Test(arguments: [
        (ActivityLevel.low, 2250), (.moderate, 2620), (.high, 2990),  // 1497.13 × 1.50, 1.75, 2.00
    ])
    func totalEnergy(level: ActivityLevel, expected: Int) throws {
        let measurement = try #require(BodyMeasurement(heightCm: 170, weightKg: 65))
        #expect(
            BMREquation.ganpule.totalKilocalories(for: measurement, age: 30, sex: .male, activity: level) == expected)
        #expect(
            BMREquation.ganpule.totalKilocalories(for: measurement, age: 19, sex: .male, activity: level) == nil)
    }

    @Test(arguments: [
        (17, nil, nil, nil), (18, "1.5", "1.75", "2"), (64, "1.5", "1.75", "2"), (65, "1.5", "1.7", "1.9"),
        (74, "1.5", "1.7", "1.9"), (75, "1.4", "1.7", nil), (79, "1.4", "1.7", nil),
    ] as [(Int, String?, String?, String?)])
    func activityFactors(age: Int, low: String?, moderate: String?, high: String?) {
        #expect(ActivityLevel.allCases.map { $0.factor(age: age)?.description } == [low, moderate, high])
    }

    @Test(arguments: [(BMREquation.ganpule, 79), (.mifflin, 78)])
    func ageLimits(equation: BMREquation, oldest: Int) throws {
        let measurement = try #require(BodyMeasurement(heightCm: 170, weightKg: 65))
        for (age, isValid) in [(19, false), (20, true), (oldest, true), (oldest + 1, false)] {
            #expect((equation.kilocalories(for: measurement, age: age, sex: .male) != nil) == isValid, "\(age)")
        }
    }

    @Test func smallestBodyIsStillPositive() throws {
        let measurement = try #require(BodyMeasurement(heightCm: 100, weightKg: 20))
        for equation in BMREquation.allCases {
            let value = try #require(
                equation.kilocalories(for: measurement, age: equation.ages.upperBound, sex: .female))
            #expect(value > 0)
        }
    }

    @Test func age() throws {
        let tokyo = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let birth = try #require(BirthDate(year: 1990, month: 2, day: 1))
        // 2027-01-31 14:59:59 UTC is 23:59:59 in Tokyo; one second later it is February there.
        let lastSecond = Date(timeIntervalSince1970: 1_801_407_599)
        #expect(birth.age(at: lastSecond, timeZone: tokyo) == 36)
        #expect(birth.age(at: lastSecond.addingTimeInterval(1), timeZone: tokyo) == 37)
        #expect(BirthDate(year: 2027, month: 1, day: 31)?.age(at: lastSecond, timeZone: tokyo) == 0)
        #expect(BirthDate(year: 2027, month: 2, day: 1)?.age(at: lastSecond, timeZone: tokyo) == nil)
    }

    @Test func leapDay() throws {
        let birth = try #require(BirthDate(year: 2000, month: 2, day: 29))
        let february28 = try #require(BirthDate(year: 2027, month: 2, day: 28)?.date(timeZone: .gmt))
        #expect(birth.age(at: february28, timeZone: .gmt) == 26)
        #expect(birth.age(at: february28.addingTimeInterval(86_400), timeZone: .gmt) == 27)
    }

    @Test(arguments: ["Asia/Tokyo", "America/Los_Angeles", "Pacific/Kiritimati", "America/Sao_Paulo"])
    func datesKeepTheirDay(zone: String) throws {
        let timeZone = try #require(TimeZone(identifier: zone))
        for (year, month, day) in [(1948, 5, 2), (1990, 1, 1), (2000, 2, 29), (1985, 11, 2)] {
            let birth = try #require(BirthDate(year: year, month: month, day: day))
            let date = try #require(birth.date(timeZone: timeZone))
            #expect(BirthDate(date, timeZone: timeZone) == birth)
        }
    }

    @Test func storedForm() {
        let birth = BirthDate(year: 1990, month: 5, day: 7)
        #expect(birth?.rawValue == "1990-05-07")
        #expect(BirthDate(rawValue: "1990-05-07") == birth)
        #expect(BirthDate(rawValue: "1990-05") == BirthDate(year: 1990, month: 5, day: 1))
        for text in ["", "1990", "1990-13-01", "1990-02-30", "1990-05-", "1990-05-01-1", "x-05-01"] {
            #expect(BirthDate(rawValue: text) == nil, "\(text)")
        }
    }
}
