import BodyMetrics
import Foundation

/// Unsaved edits to the best weight. Typing in one field recalculates the other.
@MainActor
struct BestWeightDraft {
    private let model: DashboardModel
    private(set) var isEdited = false
    private(set) var weightText = ""
    private(set) var bmiText = ""
    /// In kilograms, whichever field was typed in.
    private(set) var state = InputState.empty

    init(model: DashboardModel) {
        self.model = model
        if let weight = model.settings.bestWeightKg {
            state = .valid(weight)
            weightText = model.weightText(weight)
            bmiText = model.bmiText(weightKg: weight)
        }
    }

    // Text fields can write back an unchanged value when focus moves; that is not an edit.

    mutating func editWeight(_ text: String) {
        guard text != weightText else { return }
        weightText = text
        state = model.parseWeight(text)
        isEdited = true
        if case .valid(let weight) = state { bmiText = model.bmiText(weightKg: weight) } else { bmiText = "" }
    }

    mutating func editBMI(_ text: String) {
        guard text != bmiText else { return }
        bmiText = text
        state = model.parseBMI(text)
        isEdited = true
        if case .valid(let weight) = state { weightText = model.weightText(weight) } else { weightText = "" }
    }

    var canSave: Bool {
        if case .valid = state { true } else { false }
    }

    func save() {
        if isEdited, case .valid(let weight) = state { model.settings.bestWeightKg = weight }
    }
}
