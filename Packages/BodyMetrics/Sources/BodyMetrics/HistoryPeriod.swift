import Foundation

public enum HistoryPeriod: String, CaseIterable, Sendable {
    case week, month, year, all

    /// Start of the first day shown, or `nil` for everything.
    public func start(endingAt now: Date, calendar: Calendar) -> Date? {
        let first: Date? = switch self {
        case .week: calendar.date(byAdding: .day, value: -6, to: now)
        case .month: calendar.date(byAdding: .month, value: -1, to: now)
        case .year: calendar.date(byAdding: .year, value: -1, to: now)
        case .all: nil
        }
        return first.map(calendar.startOfDay(for:))
    }
}
