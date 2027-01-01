import BodyMetrics
import Charts
import SwiftUI

struct HistoryChart: View {
    private enum Metric: String, CaseIterable {
        case weight, bmi
    }

    private struct Point: Identifiable {
        let id: UUID
        let date: Date
        let value: Double
    }

    let records: [HistoryRecord]
    let settings: SettingsStore

    @Environment(\.calendar) private var calendar
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var metric = Metric.weight
    @State private var period = HistoryPeriod.month

    var body: some View {
        let points = points
        VStack(alignment: .leading, spacing: 12) {
            picker("history.metric", selection: $metric) { LocalizedStringKey("history.metric.\($0.rawValue)" as String) }
            picker("history.period", selection: $period) { LocalizedStringKey("history.period.\($0.rawValue)" as String) }
            if points.isEmpty {
                Text("history.period.empty")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, minHeight: 200)
            } else {
                chart(points)
                    .frame(height: 200)
                    // Axis labels overlap at larger sizes. The list below has every value in full size.
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .accessibilityIdentifier("history.chart")
            }
        }
        .padding(.vertical, 6)
    }

    private func chart(_ points: [Point]) -> some View {
        Chart(points) { point in
            LineMark(x: .value("record.date", point.date), y: .value(metricName, point.value))
                .foregroundStyle(Color.accentColor)
            // A dot for every day of several years would hide the line.
            if points.count <= 60 {
                PointMark(x: .value("record.date", point.date), y: .value(metricName, point.value))
                    .foregroundStyle(Color.accentColor)
                    .symbolSize(24)
            }
        }
        // The whole period, so a few records close together do not fill it.
        // Dates are written to the right of their grid line, so the last one needs room to not be cut off.
        .chartXScale(domain: start...Date.now, range: .plotDimension(endPadding: dynamicTypeSize > .large ? 50 : 40))
        .chartYScale(domain: .automatic(includesZero: false))
        // The default label color is too faint for text.
        .chartXAxis {
            AxisMarks {
                AxisGridLine()
                // "12月27日" is wider than the space between two weeks at larger sizes, "12/27" is not.
                if showsDays {
                    AxisValueLabel(format: .dateTime.month(.defaultDigits).day())
                        .foregroundStyle(Theme.secondary)
                } else {
                    AxisValueLabel()
                        .foregroundStyle(Theme.secondary)
                }
            }
        }
        .chartYAxis {
            AxisMarks {
                AxisGridLine()
                AxisValueLabel()
                    .foregroundStyle(Theme.secondary)
            }
        }
        .chartYAxisLabel {
            Text(verbatim: metric == .weight ? settings.weightUnit.symbol : "BMI")
                .foregroundStyle(Theme.secondary)
        }
    }

    /// Over longer periods the chart marks months or years, and names them by itself.
    private var showsDays: Bool {
        Date.now.timeIntervalSince(start) < 100 * 24 * 60 * 60
    }

    private var metricName: LocalizedStringKey {
        LocalizedStringKey("history.metric.\(metric.rawValue)" as String)
    }

    private var start: Date {
        if let start = period.start(endingAt: .now, calendar: calendar) { return start }
        let week = HistoryPeriod.week.start(endingAt: .now, calendar: calendar) ?? .now
        return min(week, records.last?.date ?? week)
    }

    private var points: [Point] {
        let start = start
        return records.filter { $0.date >= start }.map { record in
            let value = switch (metric, settings.weightUnit) {
            case (.bmi, _): BMIEngine.bmi(for: record.measurement)
            case (.weight, .kilograms): record.measurement.weightKg
            case (.weight, .pounds): UnitConverter.pounds(fromKilograms: record.measurement.weightKg)
            }
            return Point(id: record.id, date: record.date, value: NSDecimalNumber(decimal: value).doubleValue)
        }
    }

    /// Segmented controls ignore Dynamic Type.
    @ViewBuilder
    private func picker<Value: Hashable & CaseIterable>(
        _ title: LocalizedStringKey, selection: Binding<Value>, name: @escaping (Value) -> LocalizedStringKey
    ) -> some View where Value.AllCases: RandomAccessCollection {
        let picker = Picker(title, selection: selection) {
            ForEach(Value.allCases, id: \.self) { Text(name($0)) }
        }
        if dynamicTypeSize.isAccessibilitySize {
            picker.pickerStyle(.menu).tint(Theme.primary)
        } else {
            picker.pickerStyle(.segmented)
        }
    }
}
