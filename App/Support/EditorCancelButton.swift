import SwiftUI

/// Asks before unsaved edits are lost. Swiping the sheet down is off while there are any,
/// because SwiftUI cannot ask at that point.
private struct EditorCancelButton: ViewModifier {
    let isEdited: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var confirmsDiscard = false

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(isEdited)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") {
                        if isEdited { confirmsDiscard = true } else { dismiss() }
                    }
                }
            }
            .alert("discard.confirm", isPresented: $confirmsDiscard) {
                Button("discard.action", role: .destructive) { dismiss() }
                Button("discard.keep", role: .cancel) {}
            }
    }
}

extension View {
    /// The Cancel button of an editor shown as a sheet.
    func editorCancelButton(isEdited: Bool) -> some View {
        modifier(EditorCancelButton(isEdited: isEdited))
    }
}
