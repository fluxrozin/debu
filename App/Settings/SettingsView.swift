import BodyMetrics
import SwiftUI

struct SettingsView: View {
    let model: DashboardModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var confirmsReset = false

    var body: some View {
        @Bindable var settings = model.settings
        NavigationStack {
            Form {
                Section("settings.calculation") {
                    Picker("standard.title", selection: $settings.standard) {
                        ForEach(ClassificationStandard.allCases, id: \.self) { Text($0.shortName) }
                    }
                    Picker("input.height.unit", selection: Binding(
                        get: { settings.heightUnit }, set: { model.setHeightUnit($0) }
                    )) {
                        ForEach(HeightUnit.allCases, id: \.self) { Text(verbatim: $0.symbol) }
                    }
                    Picker("input.weight.unit", selection: Binding(
                        get: { settings.weightUnit }, set: { model.setWeightUnit($0) }
                    )) {
                        ForEach(WeightUnit.allCases, id: \.self) { Text(verbatim: $0.symbol) }
                    }
                }
                Section("settings.display") {
                    Picker("appearance.title", selection: $settings.appearance) {
                        ForEach(Appearance.allCases, id: \.self) { Text($0.name) }
                    }
                    Toggle("settings.nonMedical", isOn: $settings.showsNonMedicalReferences)
                    Button("settings.language") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                }
                Section("settings.data") {
                    Button("reset.title", role: .destructive) { confirmsReset = true }
                }
                Section("settings.information") {
                    NavigationLink("guide.title") { GuideView() }
                    NavigationLink("privacy.title") { PrivacyView() }
                }
            }
            .navigationTitle("settings.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("keyboard.done") { dismiss() }
                }
            }
            .alert("reset.confirm", isPresented: $confirmsReset) {
                Button("reset.action", role: .destructive) { model.reset() }
                Button("cancel", role: .cancel) {}
            }
        }
    }
}
