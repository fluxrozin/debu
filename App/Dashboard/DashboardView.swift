import BodyMetrics
import SwiftUI

struct DashboardView: View {
    var measurement: BodyMeasurement?
    var standard: ClassificationStandard

    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    GaugeView(
                        reading: measurement.map {
                            GaugeReading(measurement: $0, standard: standard, locale: locale)
                        },
                        standard: standard
                    )
                    Text("disclaimer.bmiOnly")
                        .font(.footnote)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle(Text(verbatim: "DEBU"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    DashboardView(measurement: BodyMeasurement(heightCm: 170, weightKg: 65), standard: .jasso)
}
