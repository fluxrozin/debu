import BodyMetrics
import SwiftUI

struct RecordEditor: View {
    private enum Field: Hashable {
        case centimeters, feet, inches, weight
    }

    /// `nil` adds a new record.
    let original: HistoryRecord?
    let history: HistoryStore

    @Environment(\.dismiss) private var dismiss
    @FocusState private var focus: Field?
    @State private var draft: RecordDraft
    @State private var confirmsDelete = false
    @State private var showsFailure = false

    init(original: HistoryRecord?, history: HistoryStore, model: DashboardModel) {
        self.original = original
        self.history = history
        _draft = State(
            initialValue: RecordDraft(
                record: original, lastHeightCm: model.heightCm,
                heightUnit: model.settings.heightUnit, weightUnit: model.settings.weightUnit
            ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("record.date", selection: $draft.date, in: ...Date.now)
                }
                Section {
                    NumberRow(
                        identifier: "record.weight", label: "input.weight", unit: draft.input.weightUnit.symbol,
                        text: Binding(get: { draft.input.weightText }, set: { draft.input.editWeight($0) }),
                        field: .weight, focus: $focus
                    )
                } footer: {
                    RangeHint(state: draft.input.weightState, range: draft.input.weightUnit.rawValue)
                }
                Section {
                    switch draft.input.heightUnit {
                    case .centimeters:
                        NumberRow(
                            identifier: "record.centimeters", label: "input.height", unit: "cm",
                            text: Binding(get: { draft.input.centimetersText }, set: { draft.input.editCentimeters($0) }),
                            field: .centimeters, focus: $focus
                        )
                    case .feetInches:
                        NumberRow(
                            identifier: "record.feet", label: "input.height.feet", unit: "ft",
                            text: Binding(get: { draft.input.feetText }, set: { draft.input.editFeet($0) }),
                            field: .feet, focus: $focus, keyboard: .numberPad
                        )
                        NumberRow(
                            identifier: "record.inches", label: "input.height.inches", unit: "in",
                            text: Binding(get: { draft.input.inchesText }, set: { draft.input.editInches($0) }),
                            field: .inches, focus: $focus
                        )
                    }
                } footer: {
                    RangeHint(state: draft.input.heightState, range: draft.input.heightUnit.rawValue)
                }
                if original != nil {
                    Section {
                        Button("record.delete", role: .destructive) { confirmsDelete = true }
                            .foregroundStyle(Theme.destructive)
                    }
                }
            }
            .navigationTitle(original == nil ? "record.add" : "record.edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("save") {
                        if let record = draft.record { finish(history.save(record)) }
                    }
                    .disabled(draft.record == nil)
                }
            }
            .alert("record.delete.confirm", isPresented: $confirmsDelete) {
                Button("delete", role: .destructive) {
                    if let original { finish(history.delete(original)) }
                }
                Button("cancel", role: .cancel) {}
            }
            .alert("history.saveFailed", isPresented: $showsFailure) {}
            .onAppear {
                if original == nil { focus = .weight }
            }
        }
    }

    private func finish(_ succeeded: Bool) {
        if succeeded { dismiss() } else { showsFailure = true }
    }
}
