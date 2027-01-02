import BodyMetrics
import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// The current result as a picture, drawn only when the user shares it.
struct ResultImage: Transferable {
    let reading: GaugeReading
    let standard: ClassificationStandard
    /// `nil` keeps the value out of the picture.
    let height: String?
    let weight: String?
    let spec: Int?
    /// The Beauty, Cinderella or Model weight the current weight corresponds to, if any.
    let beauty: WeightReference?
    let locale: Locale
    let colorScheme: ColorScheme

    enum Failure: Error { case notRendered }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { image in
            try await image.png()
        }
        .suggestedFileName("Irohakari.png")
    }

    @MainActor
    func png() throws -> Data {
        guard let data = rendered()?.pngData() else { throw Failure.notRendered }
        return data
    }

    /// Always at the standard text size, because nobody can scroll a picture.
    @MainActor
    func rendered(date: Date = .now) -> UIImage? {
        let content = ResultPicture(result: self, date: date)
            .environment(\.locale, locale)
            .environment(\.colorScheme, colorScheme)
            .environment(\.dynamicTypeSize, .large)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        renderer.isOpaque = true
        return renderer.uiImage
    }
}

private struct ResultPicture: View {
    let result: ResultImage
    let date: Date

    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("app.name")
                    .font(.system(.title3, design: .rounded, weight: .black))
                Spacer()
                Text(date, format: .dateTime.year().month().day())
                    .font(.footnote)
                    .foregroundStyle(Theme.secondary)
            }
            GaugeView(reading: result.reading, standard: result.standard)
            if result.beauty != nil || result.spec != nil {
                badges
            }
            if let height = result.height, let weight = result.weight {
                HStack(spacing: 12) {
                    value("input.height", height)
                    value("input.weight", weight)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(Theme.primary)
        .padding(20)
        .frame(width: 360)
        .background(Theme.background)
    }

    /// Small badges under the medical category. Neutral colors, the same for every badge: none may look like an
    /// award, because some of the weights are underweight.
    private var badges: some View {
        // The English names are too long for one line.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { badgeItems }
            VStack(spacing: 8) { badgeItems }
        }
    }

    @ViewBuilder private var badgeItems: some View {
        if let beauty = result.beauty {
            badge { Text(beauty.name) }
        }
        if let spec = result.spec {
            badge {
                HStack(spacing: 6) {
                    Text("spec.title")
                    Text(spec, format: .number.locale(result.locale))
                        .monospacedDigit()
                }
            }
        }
    }

    private func badge(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .overlay { Capsule().strokeBorder(Theme.secondary, lineWidth: 1) }
    }

    private func value(_ title: LocalizedStringKey, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.secondary)
            Text(verbatim: text)
                .font(.system(.title3, design: .rounded, weight: .heavy))
                .monospacedDigit()
        }
        .card()
    }
}
