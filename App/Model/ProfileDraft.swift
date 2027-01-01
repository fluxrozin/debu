import BodyMetrics
import Foundation

/// Unsaved birth month and sex. Both are needed before they can be saved.
struct ProfileDraft {
    var yearText = ""
    var month: Int?
    var sex: Sex?

    init(profile: BMRProfile?) {
        guard let profile else { return }
        yearText = String(profile.birth.year)
        month = profile.birth.month
        sex = profile.sex
    }

    /// Full-width digits are accepted too.
    private var year: Int? {
        let digits = yearText.trimmingCharacters(in: .whitespaces).map(\.wholeNumberValue)
        guard digits.count == 4, !digits.contains(nil) else { return nil }
        return digits.compactMap(\.self).reduce(0) { $0 * 10 + $1 }
    }

    /// `nil` until the year and month make a plausible age.
    func age(at now: Date = .now) -> Int? {
        guard let birth, let age = birth.age(at: now), age <= 120 else { return nil }
        return age
    }

    private var birth: BirthMonth? {
        guard let year, let month else { return nil }
        return BirthMonth(year: year, month: month)
    }

    /// Four digits are there, but they cannot be the user's birth year.
    func isYearInvalid(at now: Date = .now) -> Bool {
        guard yearText.count >= 4 else { return false }
        guard let year, let january = BirthMonth(year: year, month: 1), let age = january.age(at: now) else { return true }
        return age > 120
    }

    func profile(at now: Date = .now) -> BMRProfile? {
        guard age(at: now) != nil, let birth, let sex else { return nil }
        return BMRProfile(birth: birth, sex: sex)
    }
}
