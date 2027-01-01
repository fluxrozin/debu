import Foundation
import Testing

@testable import BodyMetrics

@Suite struct HistoryTests {
    private let file = HistoryFile(
        url: FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)/history.json"))
    private let tokyo = TimeZone(identifier: "Asia/Tokyo")!

    private func record(_ seconds: TimeInterval, _ height: String, _ weight: String) throws -> HistoryRecord {
        let heightCm = try #require(Decimal(string: height))
        let weightKg = try #require(Decimal(string: weight))
        let measurement = try #require(BodyMeasurement(heightCm: heightCm, weightKg: weightKg))
        return HistoryRecord(date: Date(timeIntervalSince1970: seconds), measurement: measurement)
    }

    @Test func savesWithoutLosingPrecision() throws {
        #expect(try file.load().isEmpty)
        let records = [try record(1_798_761_600.25, "170.18", "68.0388555"), try record(0, "100", "299.9")]
        try file.save(records)
        #expect(try file.load() == records)
        try file.delete()
        #expect(try file.load().isEmpty)
        try file.delete()
    }

    @Test(arguments: [
        "", "{}", "not json",
        #"{"version":1,"records":[{"id":"8C1B6D0C-5B0E-4C53-9D9E-2C5C1F0E7A11","date":0,"heightCm":"170","weightKg":"5"}]}"#,
    ])
    func damagedFilesAreNotReadAsEmpty(text: String) throws {
        try file.save([])
        try Data(text.utf8).write(to: file.url)
        #expect(throws: (any Error).self) { try file.load() }
    }

    @Test func csv() throws {
        // 2027-01-01 00:00 UTC and one day earlier.
        let records = [try record(1_798_761_600, "170", "65"), try record(1_798_675_200, "200", "99.84")]
        let text = String(decoding: HistoryCSV.data(for: records, timeZone: tokyo), as: UTF8.self)
        #expect(text == "\u{FEFF}date,height_cm,weight_kg,bmi,spec\r\n"
            + "2026-12-31 09:00:00,200,99.84,24.96,100\r\n"
            + "2027-01-01 09:00:00,170,65,22.5,105\r\n")
    }

    @Test func periods() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = tokyo
        func day(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) throws -> Date {
            try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
        }
        let now = try day(2027, 3, 31, hour: 15)
        #expect(HistoryPeriod.week.start(endingAt: now, calendar: calendar) == (try day(2027, 3, 25)))
        #expect(HistoryPeriod.month.start(endingAt: now, calendar: calendar) == (try day(2027, 2, 28)))
        #expect(HistoryPeriod.year.start(endingAt: now, calendar: calendar) == (try day(2026, 3, 31)))
        #expect(HistoryPeriod.all.start(endingAt: now, calendar: calendar) == nil)
    }
}
