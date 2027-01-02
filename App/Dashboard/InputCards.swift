import BodyMetrics
import SwiftUI

struct InputCards: View {
    enum Field: Hashable {
        case centimeters, feet, inches, weight

        var isHeight: Bool { self != .weight }
    }

    let model: DashboardModel
    @FocusState.Binding var focus: Field?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .title) private var feetWidth = 46

    var body: some View {
        let layout = dynamicTypeSize >= .xxLarge
            ? AnyLayout(VStackLayout(spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
        layout {
            heightCard
            weightCard
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var heightCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            header("input.height") {
                unitMenu(
                    "input.height.unit", selection: model.settings.heightUnit,
                    symbol: \.symbol, select: model.setHeightUnit
                )
            }
            switch model.settings.heightUnit {
            case .centimeters:
                field(.centimeters, "input.height", spokenUnit: "cm", text: model.input.centimetersText, edit: model.editCentimeters)
            case .feetInches:
                HStack(spacing: 8) {
                    field(.feet, "input.height.feet", unit: "ft", spokenUnit: "ft", text: model.input.feetText, edit: model.editFeet)
                        .frame(width: feetWidth)
                    field(.inches, "input.height.inches", unit: "in", spokenUnit: "in", text: model.input.inchesText, edit: model.editInches)
                }
            }
            error(
                for: model.input.heightState, isEditing: focus?.isHeight == true,
                range: LocalizedStringKey("error.range.\(model.settings.heightUnit.rawValue)" as String)
            )
        }
        .card()
    }

    private var weightCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            header("input.weight") {
                unitMenu(
                    "input.weight.unit", selection: model.settings.weightUnit,
                    symbol: \.symbol, select: model.setWeightUnit
                )
            }
            field(
                .weight, "input.weight", spokenUnit: model.settings.weightUnit.symbol,
                text: model.input.weightText, edit: model.editWeight
            )
            error(
                for: model.input.weightState, isEditing: focus == .weight,
                range: LocalizedStringKey("error.range.\(model.settings.weightUnit.rawValue)" as String)
            )
        }
        .card()
    }

    private func header(_ title: LocalizedStringKey, @ViewBuilder menu: () -> some View) -> some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            Spacer(minLength: 4)
            menu()
        }
    }

    private func unitMenu<Unit: Hashable & CaseIterable & Sendable>(
        _ label: LocalizedStringKey, selection: Unit,
        symbol: KeyPath<Unit, String>, select: @escaping @MainActor (Unit) -> Void
    ) -> some View where Unit.AllCases: RandomAccessCollection {
        Menu {
            Picker(label, selection: Binding(get: { selection }, set: { select($0) })) {
                ForEach(Unit.allCases, id: \.self) { Text(verbatim: $0[keyPath: symbol]) }
            }
        } label: {
            HStack(spacing: 3) {
                Text(verbatim: selection[keyPath: symbol])
                Image(systemName: "chevron.down").imageScale(.small)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.primary)
            .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
            .contentShape(.rect)
        }
        .padding(.vertical, -12)
        .accessibilityLabel(label)
        .accessibilityValue(Text(verbatim: selection[keyPath: symbol]))
    }

    /// `unit` is needed only where one card has two fields; otherwise the unit menu already shows it.
    private func field(
        _ field: Field, _ label: LocalizedStringKey, unit: String? = nil, spokenUnit: String,
        text: String,
        edit: @escaping @MainActor (String) -> Void
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            TextField(label, text: Binding(get: { text }, set: { edit($0) }), prompt: Text(verbatim: "—"))
                .font(.system(.title, design: .rounded, weight: .heavy))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .keyboardType(field == .feet ? .numberPad : .decimalPad)
                .focused($focus, equals: field)
                .accessibilityLabel(Text("\(Text(label)), \(Text(verbatim: spokenUnit))"))
                .accessibilityIdentifier("input.\(field)")
            if let unit {
                Text(verbatim: unit)
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize()
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 44)
        .contentShape(.rect)
        .onTapGesture { focus = field }
    }

    /// Out-of-range is reported only after editing, because "1" on the way to "170" is not a mistake.
    @ViewBuilder
    private func error(for state: InputState, isEditing: Bool, range: LocalizedStringKey) -> some View {
        switch state {
        case .invalid: errorText("error.invalid")
        case .outOfRange where !isEditing: errorText(range)
        default: EmptyView()
        }
    }

    private func errorText(_ message: LocalizedStringKey) -> some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.footnote.weight(.semibold))
            .fixedSize(horizontal: false, vertical: true)
    }
}
