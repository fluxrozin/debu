import Foundation

public enum Sex: String, CaseIterable, Sendable {
    case male, female
}

/// The day is never asked for, so the age goes up on the first day of the month.
public struct BirthMonth: Equatable, Sendable, RawRepresentable {
    public let year: Int
    public let month: Int

    public init?(year: Int, month: Int) {
        guard (1...9999).contains(year), (1...12).contains(month) else { return nil }
        self.year = year
        self.month = month
    }

    /// "1990-05"
    public init?(rawValue: String) {
        let parts = rawValue.split(separator: "-", omittingEmptySubsequences: false).map { Int($0) }
        guard parts.count == 2, let year = parts[0], let month = parts[1] else { return nil }
        self.init(year: year, month: month)
    }

    public var rawValue: String {
        "\(year)-\(month < 10 ? "0" : "")\(month)"
    }

    /// `nil` for a month in the future.
    public func age(at date: Date, timeZone: TimeZone = .current) -> Int? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let now = calendar.dateComponents([.year, .month], from: date)
        guard let nowYear = now.year, let nowMonth = now.month else { return nil }
        let months = (nowYear - year) * 12 + nowMonth - month
        return months < 0 ? nil : months / 12
    }
}

public struct BMRProfile: Equatable, Sendable {
    public var birth: BirthMonth
    public var sex: Sex

    public init(birth: BirthMonth, sex: Sex) {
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
