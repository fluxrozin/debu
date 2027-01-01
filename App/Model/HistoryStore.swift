import BodyMetrics
import Foundation
import Observation

/// Recorded measurements, newest first. Each change is on disk before it shows up here.
@MainActor @Observable
final class HistoryStore {
    private(set) var records: [HistoryRecord] = []
    /// The file exists but cannot be read. Nothing is written then, so the data is not lost.
    private(set) var isUnreadable = false

    @ObservationIgnored private let file: HistoryFile

    init(file: HistoryFile = HistoryStore.standardFile) {
        self.file = file
        do {
            records = Self.sorted(try file.load())
        } catch {
            isUnreadable = true
        }
    }

    nonisolated static let standardFile = HistoryFile(
        url: URL.applicationSupportDirectory.appending(path: "history.json"))

    /// Adds the record, or replaces the one with the same ID.
    func save(_ record: HistoryRecord) -> Bool {
        commit(records.filter { $0.id != record.id } + [record])
    }

    func delete(_ record: HistoryRecord) -> Bool {
        commit(records.filter { $0.id != record.id })
    }

    func deleteAll() -> Bool {
        do {
            try file.delete()
        } catch {
            return false
        }
        records = []
        isUnreadable = false
        return true
    }

    private func commit(_ changed: [HistoryRecord]) -> Bool {
        guard !isUnreadable else { return false }
        let changed = Self.sorted(changed)
        do {
            try file.save(changed)
        } catch {
            return false
        }
        records = changed
        return true
    }

    private static func sorted(_ records: [HistoryRecord]) -> [HistoryRecord] {
        records.sorted { ($0.date, $0.id.uuidString) > ($1.date, $1.id.uuidString) }
    }
}

#if DEBUG
    extension HistoryStore {
        /// About a year of made-up records in a temporary file, for screenshots.
        static func sample(now: Date = .now) -> HistoryStore {
            let url = URL.temporaryDirectory.appending(path: "sample-\(UUID().uuidString).json")
            let records = (0..<80).compactMap { index -> HistoryRecord? in
                let tenths = 650 + index / 2 + [0, 4, -3, 2, -5, 3][index % 6]
                guard let measurement = BodyMeasurement(heightCm: 170, weightKg: Decimal(tenths) / 10) else { return nil }
                return HistoryRecord(date: now.addingTimeInterval(Double(index) * -5 * 86_400 - 3_600), measurement: measurement)
            }
            try? HistoryFile(url: url).save(records)
            return HistoryStore(file: HistoryFile(url: url))
        }
    }
#endif
