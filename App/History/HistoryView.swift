import BodyMetrics
import SwiftUI

struct HistoryView: View {
    private enum Editing: Identifiable {
        case new
        case existing(HistoryRecord)

        var id: String {
            switch self {
            case .new: "new"
            case .existing(let record): record.id.uuidString
            }
        }

        var record: HistoryRecord? {
            if case .existing(let record) = self { record } else { nil }
        }
    }

    private struct Month: Identifiable {
        let start: Date
        let records: [HistoryRecord]
        var id: Date { start }
    }

    let model: DashboardModel
    let history: HistoryStore

    @Environment(\.calendar) private var calendar
    @State private var editing: Editing?
    @State private var pendingDeletion: HistoryRecord?
    @State private var showsFailure = false

    var body: some View {
        NavigationStack {
            content
                .background(Theme.background)
                .navigationTitle("tab.history")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("record.add", systemImage: "plus") { editing = .new }
                            .disabled(history.isUnreadable)
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(
                            item: HistoryExport(records: history.records), preview: SharePreview("history.export")
                        ) {
                            Label("history.export", systemImage: "square.and.arrow.up")
                        }
                        .disabled(history.records.isEmpty)
                    }
                }
        }
        .sheet(item: $editing) { editing in
            RecordEditor(original: editing.record, history: history, model: model)
                .preferredColorScheme(model.settings.appearance.colorScheme)
        }
        .alert(
            "record.delete.confirm",
            isPresented: Binding(
                get: { pendingDeletion != nil },
                set: { if !$0 { pendingDeletion = nil } }
            ),
            presenting: pendingDeletion
        ) { record in
            Button("delete", role: .destructive) {
                showsFailure = !history.delete(record)
            }
            Button("cancel", role: .cancel) {}
        }
        .alert("history.saveFailed", isPresented: $showsFailure) {}
    }

    @ViewBuilder
    private var content: some View {
        if history.isUnreadable {
            ContentUnavailableView(
                "history.unreadable", systemImage: "exclamationmark.triangle",
                description: Text("history.unreadable.detail").foregroundStyle(Theme.secondary))
        } else if history.records.isEmpty {
            ContentUnavailableView(
                "history.empty", systemImage: "calendar",
                description: Text("history.empty.detail").foregroundStyle(Theme.secondary))
        } else {
            ThemedList {
                Section {
                    HistoryChart(records: history.records, settings: model.settings)
                }
                ForEach(months) { month in
                    Section {
                        ForEach(month.records) { record in
                            Button {
                                editing = .existing(record)
                            } label: {
                                HistoryRow(record: record, settings: model.settings)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("history.row")
                            .swipeActions {
                                // Only the confirmation button performs the destructive action.
                                Button("delete") { pendingDeletion = record }
                                    .tint(.red)
                            }
                        }
                    } header: {
                        Text(month.start, format: .dateTime.year().month(.wide))
                            .foregroundStyle(Theme.secondary)
                    }
                }
            }
        }
    }

    /// Newest first, like the records.
    private var months: [Month] {
        let groups = Dictionary(grouping: history.records) { record in
            calendar.dateInterval(of: .month, for: record.date)?.start ?? record.date
        }
        return groups.sorted { $0.key > $1.key }.map { Month(start: $0.key, records: $0.value) }
    }
}

private struct HistoryRow: View {
    let record: HistoryRecord
    let settings: SettingsStore

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var dotSize = 10

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 12))
        let formatter = DisplayFormatter(locale: locale)
        let category = settings.standard.category(for: record.measurement)
        layout {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.date, format: .dateTime.month().day().weekday().hour().minute())
                    .font(.subheadline.weight(.medium))
                HStack(spacing: 6) {
                    Circle()
                        .fill(Theme.color(for: category))
                        .frame(width: dotSize, height: dotSize)
                    Text(category.name)
                        .font(.caption)
                        .foregroundStyle(Theme.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: isLarge ? .leading : .trailing, spacing: 2) {
                Text(verbatim: formatter.weightWithUnit(record.measurement.weightKg, in: settings.weightUnit))
                    .font(.system(.body, design: .rounded, weight: .bold))
                Text(verbatim: "BMI \(formatter.bmi(for: record.measurement))")
                    .font(.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .monospacedDigit()
        }
        .foregroundStyle(Theme.primary)
        .contentShape(.rect)
    }
}
