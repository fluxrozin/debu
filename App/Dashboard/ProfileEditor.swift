import BodyMetrics
import SwiftUI

/// Date of birth and sex, used only to estimate the basal metabolic rate.
struct ProfileEditor: View {
    let settings: SettingsStore

    @Environment(\.dismiss) private var dismiss
    @State private var draft: ProfileDraft

    init(settings: SettingsStore) {
        self.settings = settings
        _draft = State(initialValue: ProfileDraft(profile: settings.bmrProfile))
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
                        dismiss()
                    }
                    .disabled(draft.profile() == nil)
                }
            }
        }
    }
}
