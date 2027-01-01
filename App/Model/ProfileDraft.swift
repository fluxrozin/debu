import BodyMetrics
import Foundation

/// Unsaved date of birth and sex. Both must be chosen before they can be saved.
struct ProfileDraft {
    /// The wheels always show a date, so a new profile also needs them to be moved.
    private(set) var hasDate: Bool
    var date: Date {
        didSet { if date != oldValue { hasDate = true } }
    }
    var sex: Sex?

    init(profile: BMRProfile?) {
        let start = BirthDate(year: 1990, month: 1, day: 1)
        hasDate = profile != nil
        date = (profile?.birth ?? start)?.date() ?? .now
        sex = profile?.sex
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
