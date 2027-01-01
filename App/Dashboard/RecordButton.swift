import BodyMetrics
import SwiftUI

/// Saves the shown values with the current time. Typing alone never adds to the history.
struct RecordButton: View {
    let measurement: BodyMeasurement?
    let history: HistoryStore

    @State private var savedCount = 0
    @State private var showsSaved = false
    @State private var showsFailure = false

    // A capsule on one line, but it still fits the text when large sizes wrap it.
    private let shape = RoundedRectangle(cornerRadius: 24)

    var body: some View {
        Button {
            guard let measurement else { return }
            if history.save(HistoryRecord(date: .now, measurement: measurement)) {
                savedCount += 1
                showsSaved = true
                AccessibilityNotification.Announcement(String(localized: "record.saved")).post()
            } else {
                showsFailure = true
            }
        } label: {
            Label(
                showsSaved ? "record.saved" : "record.save",
                systemImage: showsSaved ? "checkmark" : "square.and.pencil"
            )
            .font(.headline)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(Color.accentColor)
            .background(Theme.card, in: shape)
            .overlay { shape.strokeBorder(Color.accentColor, lineWidth: 1.5) }
            .contentShape(shape)
        }
        // The bordered style puts the text on a tint that is too close to it (4.3:1).
        .buttonStyle(.plain)
        // Briefly off after saving, so a double tap does not save twice.
        .disabled(measurement == nil || showsSaved)
        .accessibilityIdentifier("record.save")
        .sensoryFeedback(.success, trigger: savedCount)
        .task(id: savedCount) {
            guard showsSaved else { return }
            try? await Task.sleep(for: .seconds(2))
            showsSaved = false
        }
        .alert("history.saveFailed", isPresented: $showsFailure) {}
    }
}
