import Foundation

public enum HistoryCSV {
    /// Oldest first. The byte order mark makes Excel read the file as UTF-8.
    public static func data(for records: [HistoryRecord], timeZone: TimeZone = .current) -> Data {
        let dateStyle = Date.ISO8601FormatStyle(timeZone: timeZone)
            .year().month().day().dateSeparator(.dash)
            .dateTimeSeparator(.space)
            .time(includingFractionalSeconds: false).timeSeparator(.colon)
        let formatter = DisplayFormatter(locale: Locale(identifier: "en_US_POSIX"))
        let rows = records.sorted { $0.date < $1.date }.map { record in
            [
                record.date.formatted(dateStyle),
                record.measurement.heightCm.description,
                record.measurement.weightKg.description,
                formatter.bmi(for: record.measurement),
                String(SpecCalculator.spec(for: record.measurement)),
            ].joined(separator: ",")
        }
        let lines = ["date,height_cm,weight_kg,bmi,spec"] + rows
        return Data(("\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n").utf8)
    }
}
