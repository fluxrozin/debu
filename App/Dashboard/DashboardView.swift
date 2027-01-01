import BodyMetrics
import SwiftUI

struct DashboardView: View {
    let model: DashboardModel
    let history: HistoryStore

    @Environment(\.locale) private var locale
    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var focus: InputCards.Field?
    @State private var showsSettings = false
    @State private var showsBestWeight = false
    @State private var showsProfile = false
    @State private var confirmsReset = false
    @State private var showsNotice = false

    var body: some View {
        let settings = model.settings
        let measurement = model.measurement
        let reading = measurement.map {
            GaugeReading(measurement: $0, standard: settings.standard, locale: locale)
        }
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    InputCards(model: model, focus: $focus)
                    GaugeView(reading: reading, standard: settings.standard)
                    SummaryCards(measurement: measurement, settings: settings)
                    RecordButton(measurement: measurement, history: history)
                    SectionPicker(settings: settings)
                    switch settings.dashboardSection {
                    case .weight:
                        ComparisonCard(model: model, editBestWeight: { showsBestWeight = true })
                        ClassificationCard(standard: settings.standard, current: reading?.category)
                    case .metabolism:
                        BMRCard(model: model, edit: { showsProfile = true })
                    }
                    NavigationLink {
                        GuideView()
                    } label: {
                        Label("guide.title", systemImage: "info.circle")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    Text("disclaimer.bmiOnly")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("dashboard.end")
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle(Text(verbatim: "DEBU"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("reset.title", systemImage: "arrow.counterclockwise") { confirmsReset = true }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    share(reading)
                    Button("settings.title", systemImage: "gearshape") { showsSettings = true }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("keyboard.done") { focus = nil }
                }
            }
        }
        .alert("reset.confirm", isPresented: $confirmsReset) {
            Button("reset.action", role: .destructive) {
                focus = nil
                model.reset()
            }
            Button("cancel", role: .cancel) {}
        }
        .alert("notice.title", isPresented: $showsNotice) {
            Button("notice.accept") { settings.hasSeenNotice = true }
        } message: {
            Text("notice.message")
        }
        .sheet(isPresented: $showsSettings) {
            SettingsView(model: model, history: history)
                .preferredColorScheme(settings.appearance.colorScheme)
        }
        .sheet(isPresented: $showsBestWeight) {
            BestWeightEditor(model: model)
                .preferredColorScheme(settings.appearance.colorScheme)
        }
        .sheet(isPresented: $showsProfile) {
            ProfileEditor(settings: settings)
                .preferredColorScheme(settings.appearance.colorScheme)
        }
        .onAppear { showsNotice = !settings.hasSeenNotice }
    }

    @ViewBuilder
    private func share(_ reading: GaugeReading?) -> some View {
        if let reading, let height = model.heightDescription, let weight = model.weightDescription {
            let image = ResultImage(
                reading: reading, standard: model.settings.standard, height: height, weight: weight,
                locale: locale, colorScheme: colorScheme)
            ShareLink(item: image, preview: SharePreview(Text(verbatim: "DEBU"), image: image)) {
                Label("result.share", systemImage: "square.and.arrow.up")
            }
        } else {
            Button("result.share", systemImage: "square.and.arrow.up") {}
                .disabled(true)
        }
    }
}
