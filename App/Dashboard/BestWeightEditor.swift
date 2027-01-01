import BodyMetrics
import SwiftUI

/// Sets the user's own reference weight. It is never treated as a target.
struct BestWeightEditor: View {
    private enum Field: Hashable {
        case weight, bmi
    }

    let model: DashboardModel

    @Environment(\.dismiss) private var dismiss
    @FocusState private var focus: Field?
    @State private var draft: BestWeightDraft

    init(model: DashboardModel) {
        self.model = model
        _draft = State(initialValue: BestWeightDraft(model: model))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NumberRow(
                        identifier: "bestWeight.weight", label: "input.weight", unit: model.settings.weightUnit.symbol,
                        text: Binding(get: { draft.weightText }, set: { draft.editWeight($0) }),
                        field: .weight, focus: $focus
                    )
                    NumberRow(
                        identifier: "bestWeight.bmi", label: "guide.bmi.title", unit: nil,
                        text: Binding(get: { draft.bmiText }, set: { draft.editBMI($0) }),
                        field: .bmi, focus: $focus
                    )
                    .disabled(model.heightCm == nil)
                    if case .valid(let weight) = draft.state, let measurement = model.measurement(weightKg: weight) {
                        LabeledContent("bestWeight.category") {
                            Text(model.settings.standard.category(for: measurement).name)
                                .foregroundStyle(Theme.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("bestWeight.category")
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        RangeHint(state: draft.state, range: model.settings.weightUnit.rawValue)
                        Text(model.heightCm == nil ? "bestWeight.needsHeight" : "bestWeight.linked")
                        Text("bestWeight.footnote")
                    }
                    .foregroundStyle(Theme.secondary)
                }
                if model.settings.bestWeightKg != nil {
                    Section {
                        Button("bestWeight.delete", role: .destructive) {
                            model.settings.bestWeightKg = nil
                            dismiss()
                        }
                        .foregroundStyle(Theme.destructive)
                    }
                }
            }
            .navigationTitle("bestWeight.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("save") {
                        draft.save()
                        dismiss()
                    }
                    .disabled(!draft.canSave)
                }
            }
            .onAppear { focus = .weight }
        }
    }
}
