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
            ThemedForm {
                Section {
                    if let picture = image.rendered() {
                        Image(uiImage: picture)
                            .resizable()
                            .scaledToFit()
                            .accessibilityLabel("share.preview")
                            .accessibilityIdentifier("share.preview")
                            // Leaves room for the switches, so their effect on the picture is visible.
                            .containerRelativeFrame(.vertical) { height, _ in height * 0.5 }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .listRowInsets(EdgeInsets())
                    }
                }
                Section {
                    Toggle("share.measurements", isOn: $settings.sharesMeasurements)
                        .tint(Color.accentColor)
                    Toggle("share.spec", isOn: $settings.sharesSpec)
                        .tint(Color.accentColor)
                } footer: {
                    Text("share.spec.footnote")
                        .foregroundStyle(Theme.secondary)
                }
            }
            .navigationTitle("share.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("share.action") { share = ImageShareState(isPresented: true) }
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
