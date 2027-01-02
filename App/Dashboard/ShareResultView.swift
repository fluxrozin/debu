import BodyMetrics
import CoreTransferable
import SwiftUI
import UIKit

/// Shows the picture before it is shared, and lets the user keep height, weight and the spec out of it.
struct ShareResultView: View {
    let model: DashboardModel
    let measurement: BodyMeasurement

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var share = ImageShareState()

    var body: some View {
        @Bindable var settings = model.settings
        let includes = settings.sharesMeasurements
        let image = ResultImage(
            reading: GaugeReading(measurement: measurement, standard: settings.standard, locale: locale),
            standard: settings.standard,
            height: includes ? model.heightDescription : nil,
            weight: includes ? model.weightDescription : nil,
            spec: settings.sharesSpec ? SpecCalculator.spec(for: measurement) : nil,
            beauty: WeightReferenceCatalog.nonMedical(matching: measurement),
            locale: locale, colorScheme: colorScheme)
        NavigationStack {
            Form {
                Section {
                    Toggle("share.measurements", isOn: $settings.sharesMeasurements)
                    Toggle("share.spec", isOn: $settings.sharesSpec)
                    Button {
                        share = ImageShareState(isPresented: true)
                    } label: {
                        Label("share.action", systemImage: "square.and.arrow.up")
                    }
                } footer: {
                    Text("share.spec.footnote")
                        .foregroundStyle(Theme.secondary)
                }
                Section {
                    if let picture = image.rendered() {
                        Image(uiImage: picture)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 360)
                            .frame(maxWidth: .infinity)
                            .listRowInsets(EdgeInsets())
                            .accessibilityLabel("share.preview")
                            .accessibilityIdentifier("share.preview")
                    }
                } header: {
                    SectionHeader("share.preview")
                }
            }
            .navigationTitle("share.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("keyboard.done") { dismiss() }
                }
            }
        }
        .sheet(isPresented: $share.isPresented, onDismiss: { share.didDismiss = true }) {
            ImageShareSheet(image: image) { completed, error in
                share.finish(completed: completed, error: error)
            }
        }
        .onChange(of: share.shouldClosePreview) { _, shouldClose in
            if shouldClose { dismiss() }
        }
    }
}

private struct ImageShareSheet: UIViewControllerRepresentable {
    let image: ResultImage
    let finish: @MainActor (Bool, (any Error)?) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let provider = NSItemProvider()
        let result = image
        provider.register(result)
        let items = UIActivityItemsConfiguration(itemProviders: [provider])
        items.metadataProvider = { key in
            key == .title ? String(localized: "app.name") : nil
        }
        let controller = UIActivityViewController(activityItemsConfiguration: items)
        controller.completionWithItemsHandler = { [finish] _, completed, _, error in
            Task { @MainActor in finish(completed, error) }
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
