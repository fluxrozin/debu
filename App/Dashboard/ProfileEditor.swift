import BodyMetrics
import SwiftUI

/// Date of birth, sex and activity level, used only to estimate energy use.
struct ProfileEditor: View {
    let settings: SettingsStore

    @Environment(\.dismiss) private var dismiss
    @State private var draft: ProfileDraft

    init(settings: SettingsStore) {
        self.settings = settings
        _draft = State(initialValue: ProfileDraft(profile: settings.bmrProfile, activity: settings.activityLevel))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker(
                        "profile.birthDate", selection: $draft.date, in: ProfileDraft.range(), displayedComponents: .date
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)
                    Picker("profile.sex", selection: $draft.sex) {
                        Text("profile.unselected").tag(Sex?.none)
                        ForEach(Sex.allCases, id: \.self) { Text($0.name).tag(Optional($0)) }
                    }
                    .tint(Theme.secondary)
                    if let age = draft.age() {
                        LabeledContent("profile.age") {
                            Text(verbatim: age.formatted())
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                } header: {
                    SectionHeader("profile.birthDate")
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        if !draft.hasDate {
                            Text("profile.birthDate.hint")
                        }
                        Text("profile.sex.hint")
                        Text("profile.footnote")
                    }
                    .foregroundStyle(Theme.secondary)
                }
                Section {
                    Picker("activity.title", selection: Binding(
                        get: { draft.activity() }, set: { draft.choose($0) }
                    )) {
                        ForEach(draft.levels(), id: \.self) { level in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(level.name)
                                Text(level.detail)
                                    .font(.footnote)
                                    .foregroundStyle(Theme.secondary)
                            }
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    SectionHeader("activity.title")
                }
                if settings.bmrProfile != nil {
                    Section {
                        Button("profile.delete", role: .destructive) {
                            settings.bmrProfile = nil
                            dismiss()
                        }
                        .foregroundStyle(Theme.destructive)
                    }
                }
            }
            .navigationTitle("profile.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("save") {
                        settings.bmrProfile = draft.profile()
                        settings.activityLevel = draft.activity()
                        dismiss()
                    }
                    .disabled(draft.profile() == nil)
                }
            }
        }
    }
}
