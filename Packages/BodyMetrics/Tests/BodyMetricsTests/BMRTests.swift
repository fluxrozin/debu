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
        let birth = try #require(BirthMonth(year: 1990, month: 2))
        // 2027-01-31 14:59:59 UTC is 23:59:59 in Tokyo; one second later it is February there.
        let lastSecond = Date(timeIntervalSince1970: 1_801_407_599)
        #expect(birth.age(at: lastSecond, timeZone: tokyo) == 36)
        #expect(birth.age(at: lastSecond.addingTimeInterval(1), timeZone: tokyo) == 37)
        #expect(BirthMonth(year: 2027, month: 2)?.age(at: lastSecond, timeZone: tokyo) == nil)
        #expect(BirthMonth(year: 2027, month: 1)?.age(at: lastSecond, timeZone: tokyo) == 0)
    }

    @Test func storedForm() {
        #expect(BirthMonth(rawValue: "1990-05") == BirthMonth(year: 1990, month: 5))
        #expect(BirthMonth(year: 1990, month: 5)?.rawValue == "1990-05")
        for text in ["", "1990", "1990-13", "1990-0", "1990-05-01", "x-05", "-5"] {
            #expect(BirthMonth(rawValue: text) == nil, "\(text)")
        }
    }
}
