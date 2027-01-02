import BodyMetrics
import Foundation
import Testing

@testable import Irohakari

@MainActor
@Suite struct HistoryStoreTests {
    private let file = HistoryFile(url: URL.temporaryDirectory.appending(path: "tests-\(UUID().uuidString)/history.json"))
    private let japan = Locale(identifier: "ja_JP")
    private let us = Locale(identifier: "en_US")

    private func record(daysAgo: Double, weight: Decimal) throws -> HistoryRecord {
        HistoryRecord(
            date: Date(timeIntervalSince1970: 1_798_761_600 - daysAgo * 86_400),
            measurement: try #require(BodyMeasurement(heightCm: 170, weightKg: weight)))
    }

    @Test func addEditDeleteSurviveRelaunch() throws {
        let store = HistoryStore(file: file)
        let old = try record(daysAgo: 2, weight: 66)
        var new = try record(daysAgo: 1, weight: 65)
        #expect(store.save(old) && store.save(new))
        #expect(HistoryStore(file: file).records == [new, old])

        // Moving a record earlier keeps the list in date order.
        new.date = old.date.addingTimeInterval(-60)
        #expect(store.save(new))
        #expect(HistoryStore(file: file).records == [old, new])

        #expect(store.delete(old))
        #expect(HistoryStore(file: file).records == [new])
        #expect(store.deleteAll())
        #expect(store.records.isEmpty && HistoryStore(file: file).records.isEmpty)
    }

    @Test func damagedFileIsNeverOverwritten() throws {
        try file.save([])
        let damaged = Data("damaged".utf8)
        try damaged.write(to: file.url)
        let store = HistoryStore(file: file)
        #expect(store.isUnreadable)
        #expect(!store.save(try record(daysAgo: 0, weight: 65)))
        #expect(try Data(contentsOf: file.url) == damaged)
        #expect(store.deleteAll() && !store.isUnreadable)
        #expect(store.save(try record(daysAgo: 0, weight: 65)))
    }

    @Test func failedSaveLeavesTheListUnchanged() throws {
        // A file where the folder should be makes every save fail.
        let blocker = URL.temporaryDirectory.appending(path: "tests-\(UUID().uuidString)")
        try Data().write(to: blocker)
        let store = HistoryStore(file: HistoryFile(url: blocker.appending(path: "history.json")))
        #expect(!store.save(try record(daysAgo: 0, weight: 65)))
        #expect(store.records.isEmpty)
    }

    @Test func untouchedFieldsKeepPrecision() throws {
        let measurement = try #require(
            BodyMeasurement(heightCm: Decimal(17018) / 100, weightKg: Decimal(680_388_555) / 10_000_000))
        let original = HistoryRecord(date: Date(timeIntervalSince1970: 0), measurement: measurement)
        var draft = RecordDraft(
            record: original, lastHeightCm: nil, units: .imperial, locale: us)
        #expect(draft.input.feetText == "5" && draft.input.inchesText == "7.0" && draft.input.weightText == "150.0")
        draft.input.editWeight("150.0")
        draft.input.editInches("7.0")
        #expect(draft.record == original && !draft.isEdited)

        draft.input.editWeight("151")
        #expect(draft.isEdited)
        #expect(draft.record?.id == original.id)
        #expect(draft.record?.measurement.heightCm == measurement.heightCm)
        #expect(draft.record?.measurement.weightKg != measurement.weightKg)
    }

    @Test func newRecordNeedsAWeight() {
        var draft = RecordDraft(
            record: nil, lastHeightCm: 170, units: .metric, locale: japan)
        // The height is filled in, not typed, so closing loses nothing.
        #expect(draft.input.centimetersText == "170.0" && draft.record == nil && !draft.isEdited)
        draft.input.editWeight("6")
        #expect(draft.record == nil && draft.isEdited)
        draft.input.editWeight("65")
        #expect(draft.record?.measurement == BodyMeasurement(heightCm: 170, weightKg: 65))
        draft.input.editCentimeters("")
        #expect(draft.record == nil)
    }

    @Test func changingOnlyTheDateIsAnEdit() {
        let now = Date(timeIntervalSince1970: 1_798_761_600)
        var draft = RecordDraft(record: nil, lastHeightCm: nil, units: .metric, now: now, locale: japan)
        draft.date = now.addingTimeInterval(-60)
        #expect(draft.isEdited)
        draft.date = now
        #expect(!draft.isEdited)
    }
}
