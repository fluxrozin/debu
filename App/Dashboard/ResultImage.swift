import BodyMetrics
import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// The current result as a picture, drawn only when the user shares it.
struct ResultImage: Transferable {
    let reading: GaugeReading
    let standard: ClassificationStandard
    let height: String
    let weight: String
    let locale: Locale
    let colorScheme: ColorScheme

    enum Failure: Error { case notRendered }

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { image in
            try await image.png()
        }
        .suggestedFileName("DEBU.png")
    }

    /// Always at the standard text size, because nobody can scroll a picture.
    @MainActor
    func png(date: Date = .now) throws -> Data {
        let content = ResultPicture(result: self, date: date)
            .environment(\.locale, locale)
            .environment(\.colorScheme, colorScheme)
            .environment(\.dynamicTypeSize, .large)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 3
        renderer.isOpaque = true
        guard let data = renderer.uiImage?.pngData() else { throw Failure.notRendered }
        return data
    }
}

private struct ResultPicture: View {
    let result: ResultImage
    let date: Date

    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: "DEBU")
                    .font(.system(.title3, design: .rounded, weight: .black))
                Spacer()
                Text(date, format: .dateTime.year().month().day())
                    .font(.footnote)
                    .foregroundStyle(Theme.secondary)
            }
            GaugeView(reading: result.reading, standard: result.standard)
            HStack(spacing: 12) {
                value("input.height", result.height)
                value("input.weight", result.weight)
            }
            .fixedSize(horizontal: false, vertical: true)
            Text("disclaimer.bmiOnly")
                .font(.caption)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(Theme.primary)
        .padding(20)
        .frame(width: 360)
        .background(Theme.background)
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
