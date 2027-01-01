import BodyMetrics
import SwiftUI

struct SettingsView: View {
    let model: DashboardModel
    let history: HistoryStore

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var confirmsReset = false
    @State private var confirmsDeleteHistory = false
    @State private var showsFailure = false

    var body: some View {
        @Bindable var settings = model.settings
        NavigationStack {
            Form {
                Section {
                    Picker("standard.title", selection: $settings.standard) {
                        ForEach(ClassificationStandard.allCases, id: \.self) { Text($0.shortName) }
                    }
                    .tint(Theme.secondary)
                    Picker("input.height.unit", selection: Binding(
                        get: { settings.heightUnit }, set: { model.setHeightUnit($0) }
                    )) {
                        ForEach(HeightUnit.allCases, id: \.self) { Text(verbatim: $0.symbol) }
                    }
                    .tint(Theme.secondary)
                    Picker("input.weight.unit", selection: Binding(
                        get: { settings.weightUnit }, set: { model.setWeightUnit($0) }
                    )) {
                        ForEach(WeightUnit.allCases, id: \.self) { Text(verbatim: $0.symbol) }
                    }
                    .tint(Theme.secondary)
                    NavigationLink {
                        EquationPicker(settings: settings)
                    } label: {
                        LabeledContent("bmr.equation.title") {
                            Text(settings.bmrEquation.name)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                } header: {
                    SectionHeader("settings.calculation")
                }
                Section {
                    Picker("appearance.title", selection: $settings.appearance) {
                        ForEach(Appearance.allCases, id: \.self) { Text($0.name) }
                    }
                    .tint(Theme.secondary)
                    Toggle("settings.nonMedical", isOn: $settings.showsNonMedicalReferences)
                    Button("settings.language") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                } header: {
                    SectionHeader("settings.display")
                }
                Section {
                    Button("reset.title", role: .destructive) { confirmsReset = true }
                        .foregroundStyle(Theme.destructive)
                    if !history.records.isEmpty || history.isUnreadable {
                        Button("history.deleteAll", role: .destructive) { confirmsDeleteHistory = true }
                            .foregroundStyle(Theme.destructive)
                    }
                } header: {
                    SectionHeader("settings.data")
                }
                Section {
                    NavigationLink("guide.title") { GuideView() }
                    NavigationLink("privacy.title") { PrivacyView() }
                } header: {
                    SectionHeader("settings.information")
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
            .alert("history.deleteAll.confirm", isPresented: $confirmsDeleteHistory) {
                Button("delete", role: .destructive) { showsFailure = !history.deleteAll() }
                Button("cancel", role: .cancel) {}
            } message: {
                Text("history.deleteAll.detail")
            }
            .alert("history.saveFailed", isPresented: $showsFailure) {}
        }
    }
}
