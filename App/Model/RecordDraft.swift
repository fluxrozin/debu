import BodyMetrics
import Foundation

/// Unsaved edits to a record.
struct RecordDraft {
    var date: Date
    var input: MeasurementInput

    private let id: UUID

    /// `record` is `nil` for a new record, which starts from the last height.
    init(
        record: HistoryRecord?, lastHeightCm: Decimal?, heightUnit: HeightUnit, weightUnit: WeightUnit,
        now: Date = .now, locale: Locale = .current
    ) {
        id = record?.id ?? UUID()
        date = record?.date ?? now
        input = MeasurementInput(
            heightCm: record?.measurement.heightCm ?? lastHeightCm, weightKg: record?.measurement.weightKg,
            heightUnit: heightUnit, weightUnit: weightUnit, locale: locale)
    }

    /// `nil` until both values are valid.
    var record: HistoryRecord? {
        input.measurement.map { HistoryRecord(id: id, date: date, measurement: $0) }
    }
}
