import BodyMetrics
import SwiftUI

/// A labeled number field for forms.
struct NumberRow<Field: Hashable>: View {
    let identifier: String
    let label: LocalizedStringKey
    let unit: String?
    let text: Binding<String>
    let field: Field
    let focus: FocusState<Field?>.Binding
    var keyboard = UIKeyboardType.decimalPad

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        layout {
            Text(label)
                .accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline) {
                TextField(label, text: text, prompt: Text(verbatim: "—"))
                    .font(.system(.title2, design: .rounded, weight: .heavy))
                    .monospacedDigit()
                    .multilineTextAlignment(isLarge ? .leading : .trailing)
                    .keyboardType(keyboard)
                    .focused(focus, equals: field)
                    .accessibilityLabel(unit.map { Text("\(Text(label)), \(Text(verbatim: $0))") } ?? Text(label))
                    .accessibilityIdentifier(identifier)
                if let unit {
                    Text(verbatim: unit)
                        .foregroundStyle(Theme.secondary)
                        .accessibilityHidden(true)
                }
            }
        }
        .contentShape(.rect)
        .onTapGesture { focus.wrappedValue = field }
    }
}

/// Always visible, so the text does not jump while "1" becomes "170".
struct RangeHint: View {
    let state: InputState
    let range: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if state == .invalid {
                Text("error.invalid").bold()
            }
            Text(LocalizedStringKey("error.range.\(range)" as String))
                .bold(isOutOfRange)
        }
        .foregroundStyle(Theme.secondary)
    }

    private var isOutOfRange: Bool {
        if case .outOfRange = state { true } else { false }
    }
}
