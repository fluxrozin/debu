import BodyMetrics
import SwiftUI

/// Sets the user's own reference weight. It is never treated as a target.
struct BestWeightEditor: View {
    let model: DashboardModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @FocusState private var isFocused: Bool
    @State private var text: String
    private let initialText: String

    init(model: DashboardModel) {
        self.model = model
        initialText = model.bestWeightText
        _text = State(initialValue: initialText)
    }

    var body: some View {
        let unit = model.settings.weightUnit
        let state = model.parseWeight(text)
        NavigationStack {
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        TextField("bestWeight.title", text: $text, prompt: Text(verbatim: "—"))
                            .font(.system(.title, design: .rounded, weight: .heavy))
                            .monospacedDigit()
                            .keyboardType(.decimalPad)
                            .focused($isFocused)
                            .accessibilityLabel(Text("\(Text("bestWeight.title")), \(Text(verbatim: unit.symbol))"))
                            .accessibilityIdentifier("bestWeight.field")
                        Text(verbatim: unit.symbol)
                            .foregroundStyle(Theme.secondary)
                            .accessibilityHidden(true)
                    }
                    if case .valid(let weight) = state, let measurement = model.measurement(weightKg: weight) {
                        LabeledContent {
                            Text(model.settings.standard.category(for: measurement).name)
                                .foregroundStyle(Theme.secondary)
                        } label: {
                            Text(verbatim: "BMI \(DisplayFormatter(locale: locale).bmi(for: measurement))")
                        }
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        switch state {
                        case .invalid: Text("error.invalid").bold()
                        case .outOfRange: Text(LocalizedStringKey("error.range.\(unit.rawValue)" as String)).bold()
                        default: EmptyView()
                        }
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
                        // Unchanged text is rounded, so saving it would lose precision.
                        if case .valid(let weight) = state, text != initialText {
                            model.settings.bestWeightKg = weight
                        }
                        dismiss()
                    }
                    .disabled(!isValid(state))
                }
            }
            .onAppear { isFocused = true }
        }
    }

    private func isValid(_ state: InputState) -> Bool {
        if case .valid = state { true } else { false }
    }
}
