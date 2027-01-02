import BodyMetrics
import SwiftUI

/// A page of its own, because a menu cuts off the equation names at large text sizes.
struct EquationPicker: View {
    @Bindable var settings: SettingsStore

    var body: some View {
        ThemedList {
            Section {
                Picker("bmr.equation.title", selection: $settings.bmrEquation) {
                    ForEach(BMREquation.allCases, id: \.self) { Text($0.name) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } footer: {
                Text("guide.bmr.equations")
                    .foregroundStyle(Theme.secondary)
            }
        }
        .navigationTitle("bmr.equation.title")
        .navigationBarTitleDisplayMode(.inline)
    }
}
