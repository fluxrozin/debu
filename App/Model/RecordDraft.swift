import BodyMetrics
import Foundation

/// Unsaved edits to a record.
struct RecordDraft {
    var date: Date
    var input: MeasurementInput

    private let id: UUID
    private let originalDate: Date
    private let originalTexts: [String]

    /// `record` is `nil` for a new record, which starts from the last height.
    init(
        record: HistoryRecord?, lastHeightCm: Decimal?, units: MeasurementUnits,
        now: Date = .now, locale: Locale = .current
    ) {
        id = record?.id ?? UUID()
        date = record?.date ?? now
        input = MeasurementInput(
            heightCm: record?.measurement.heightCm ?? lastHeightCm, weightKg: record?.measurement.weightKg,
            units: units, locale: locale)
        originalDate = date
        originalTexts = input.texts
    }

    var isEdited: Bool {
        date != originalDate || input.texts != originalTexts
    }

    /// `nil` until both values are valid.
    var record: HistoryRecord? {
        input.measurement.map { HistoryRecord(id: id, date: date, measurement: $0) }
    }
}
