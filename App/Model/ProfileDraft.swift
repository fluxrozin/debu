import BodyMetrics
import Foundation

/// Unsaved date of birth, sex and activity level. The first two must be chosen before they can be saved.
struct ProfileDraft {
    /// The wheels always show a date, so a new profile also needs them to be moved.
    private var hasDate: Bool
    var date: Date {
        didSet { if date != oldValue { hasDate = true } }
    }
    var sex: Sex?
    private var chosenActivity: ActivityLevel
    private let original: (hasDate: Bool, date: Date, sex: Sex?, activity: ActivityLevel)

    init(profile: BMRProfile?, activity: ActivityLevel) {
        let start = BirthDate(year: 1990, month: 1, day: 1)
        hasDate = profile != nil
        date = (profile?.birth ?? start)?.date() ?? .now
        sex = profile?.sex
        chosenActivity = activity
        original = (hasDate, date, sex, activity)
    }

    var isEdited: Bool {
        (hasDate, date, sex, chosenActivity) != original
    }

    /// From age 75 there is no "high" level, so the one below it is selected.
    func activity(at now: Date = .now) -> ActivityLevel {
        let levels = levels(at: now)
        return levels.contains(chosenActivity) ? chosenActivity : levels.last ?? .moderate
    }

    mutating func choose(_ activity: ActivityLevel) {
        chosenActivity = activity
    }

    /// Levels that exist for the age, lowest first.
    func levels(at now: Date = .now) -> [ActivityLevel] {
        let age = age(at: now) ?? 0
        let known = ActivityLevel.allCases.filter { $0.factor(age: age) != nil }
        return known.isEmpty ? ActivityLevel.allCases : known
    }

    static func range(at now: Date = .now) -> ClosedRange<Date> {
        let first = Calendar(identifier: .gregorian).date(byAdding: .year, value: -120, to: now) ?? .distantPast
        return first...now
    }

    /// `nil` until a date is chosen.
    func age(at now: Date = .now) -> Int? {
        hasDate ? BirthDate(date)?.age(at: now) : nil
    }

    func profile(at now: Date = .now) -> BMRProfile? {
        guard age(at: now) != nil, let birth = BirthDate(date), let sex else { return nil }
        return BMRProfile(birth: birth, sex: sex)
    }
}
