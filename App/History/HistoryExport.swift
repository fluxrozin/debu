import BodyMetrics
import CoreTransferable
import UniformTypeIdentifiers

/// The CSV is created only when the user picks where to send it.
struct HistoryExport: Transferable {
    let records: [HistoryRecord]

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { export in
            HistoryCSV.data(for: export.records)
        }
        .suggestedFileName("Irohakari-history.csv")
    }
}
