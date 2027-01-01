import Foundation

public enum Sex: String, CaseIterable, Sendable {
    case male, female
}

/// A calendar day, independent of the time zone it was entered in.
public struct BirthDate: Equatable, Sendable, RawRepresentable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init?(year: Int, month: Int, day: Int) {
        let components = DateComponents(year: year, month: month, day: day)
        guard (1...9999).contains(year), components.isValidDate(in: Self.calendar(.gmt)) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    public init?(_ date: Date, timeZone: TimeZone = .current) {
        let parts = Self.calendar(timeZone).dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else { return nil }
        self.init(year: year, month: month, day: day)
    }

    /// "1990-05-20". The first version stored "1990-05", which counts as the first of the month.
    public init?(rawValue: String) {
        let parts = rawValue.split(separator: "-", omittingEmptySubsequences: false).map { Int($0) }
        guard (2...3).contains(parts.count), let year = parts[0], let month = parts[1],
            let day = parts.count == 3 ? parts[2] : 1
        else { return nil }
        self.init(year: year, month: month, day: day)
    }

    public var rawValue: String {
        func twoDigits(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }
        return "\(year)-\(twoDigits(month))-\(twoDigits(day))"
    }

    /// Noon, which exists on every day in every time zone.
    public func date(timeZone: TimeZone = .current) -> Date? {
        Self.calendar(timeZone).date(from: DateComponents(year: year, month: month, day: day, hour: 12))
    }

    /// `nil` for a day in the future. Someone born on February 29 turns a year older on March 1 in other years.
    public func age(at date: Date, timeZone: TimeZone = .current) -> Int? {
        guard let today = BirthDate(date, timeZone: timeZone) else { return nil }
        let hadBirthday = (today.month, today.day) >= (month, day)
        let age = today.year - year - (hadBirthday ? 0 : 1)
        return age < 0 ? nil : age
    }

    private static func calendar(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

public struct BMRProfile: Equatable, Sendable {
    public var birth: BirthDate
    public var sex: Sex

    public init(birth: BirthDate, sex: Sex) {
        self.birth = birth
        self.sex = sex
    }
}

public enum BMREquation: String, CaseIterable, Sendable {
    /// Ganpule et al. 2007, National Institute of Health and Nutrition (Japan).
    case ganpule
    /// Mifflin et al. 1990, the simplified form from the paper. Estimates resting energy expenditure.
    case mifflin

    public static func initial(forLanguageCode code: String?) -> BMREquation {
        code == "ja" ? .ganpule : .mifflin
    }

    /// Ages the equation was checked for, starting at 20 because the app is for adults of that age.
    public var ages: ClosedRange<Int> {
        switch self {
        case .ganpule: 20...79
        case .mifflin: 20...78
        }
    }

    /// Kilocalories per day, rounded. `nil` outside the age range.
    public func kilocalories(for measurement: BodyMeasurement, age: Int, sex: Sex) -> Int? {
        guard ages.contains(age) else { return nil }
        let (height, weight, years) = (measurement.heightCm, measurement.weightKg, Decimal(age))
        let result: Decimal
        switch self {
        case .ganpule:
            let constant = Decimal(sex == .male ? 4_235 : 9_708)
            // Ten-thousandths of a megajoule.
            let energy = 481 * weight + 234 * height - 138 * years - constant
            result = energy * 100 / 4_186
        case .mifflin:
            result = 10 * weight + Decimal(625) * height / 100 - 5 * years + (sex == .male ? 5 : -161)
        }
        return NSDecimalNumber(decimal: result.roundedHalfUp(scale: 0)).intValue
    }
}
