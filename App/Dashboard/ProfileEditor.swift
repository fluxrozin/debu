import BodyMetrics
import SwiftUI

/// Birth month and sex, used only to estimate the basal metabolic rate.
struct ProfileEditor: View {
    private enum Field: Hashable {
        case year
    }

    let settings: SettingsStore

    @Environment(\.dismiss) private var dismiss
    @FocusState private var focus: Field?
    @State private var draft: ProfileDraft

    init(settings: SettingsStore) {
        self.settings = settings
        _draft = State(initialValue: ProfileDraft(profile: settings.bmrProfile))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NumberRow(
                        identifier: "profile.year", label: "profile.year", unit: nil, text: $draft.yearText,
                        field: .year, focus: $focus, keyboard: .numberPad
                    )
                    Picker("profile.month", selection: $draft.month) {
                        Text("profile.unselected").tag(Int?.none)
                        ForEach(1...12, id: \.self) { Text(verbatim: Self.monthName($0)).tag(Optional($0)) }
                    }
                    .tint(Theme.secondary)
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
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("profile.year.hint")
                            .bold(draft.isYearInvalid())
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
            .onAppear {
                if settings.bmrProfile == nil { focus = .year }
            }
        }
    }

    private static func monthName(_ month: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        // Without a locale the names are "M01" to "M12".
        calendar.locale = .current
        let symbols = calendar.standaloneMonthSymbols
        return symbols.indices.contains(month - 1) ? symbols[month - 1] : String(month)
    }
}
