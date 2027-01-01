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
                    row(
                        .weight, "input.weight", unit: model.settings.weightUnit.symbol,
                        text: Binding(get: { draft.weightText }, set: { draft.editWeight($0) })
                    )
                    row(
                        .bmi, "guide.bmi.title", unit: nil,
                        text: Binding(get: { draft.bmiText }, set: { draft.editBMI($0) })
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
                        if draft.state == .invalid {
                            Text("error.invalid").bold()
                        }
                        // Always visible, so the text does not jump while "2" becomes "21".
                        Text(LocalizedStringKey("error.range.\(model.settings.weightUnit.rawValue)" as String))
                            .bold(isOutOfRange)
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

    private var isOutOfRange: Bool {
        if case .outOfRange = draft.state { true } else { false }
    }

    private func row(
        _ field: Field, _ label: LocalizedStringKey, unit: String?, text: Binding<String>
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .accessibilityHidden(true)
            TextField(label, text: text, prompt: Text(verbatim: "—"))
                .font(.system(.title2, design: .rounded, weight: .heavy))
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
                .keyboardType(.decimalPad)
                .focused($focus, equals: field)
                .accessibilityLabel(unit.map { Text("\(Text(label)), \(Text(verbatim: $0))") } ?? Text(label))
                .accessibilityIdentifier("bestWeight.\(field)")
            if let unit {
                Text(verbatim: unit)
                    .foregroundStyle(Theme.secondary)
                    .accessibilityHidden(true)
            }
        }
        .contentShape(.rect)
        .onTapGesture { focus = field }
    }
}
