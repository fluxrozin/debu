import BodyMetrics
import Foundation

enum BMR: Equatable {
    case noProfile
    case noMeasurement(age: Int)
    case outOfRange(age: Int)
    case value(kilocalories: Int, age: Int)
}

/// Total energy expenditure at each activity level.
struct EnergyUse: Equatable {
    struct Row: Equatable {
        let level: ActivityLevel
        let factor: String
        let kilocalories: Int
    }

    let selected: Row
    let others: [Row]
}

extension DashboardModel {
    func bmr(at now: Date = .now) -> BMR {
        // No age means the clock was set to before the date of birth.
        guard let profile = settings.bmrProfile, let age = profile.birth.age(at: now) else { return .noProfile }
        guard settings.bmrEquation.ages.contains(age) else { return .outOfRange(age: age) }
        guard let measurement,
            let value = settings.bmrEquation.kilocalories(for: measurement, age: age, sex: profile.sex)
        else { return .noMeasurement(age: age) }
        return .value(kilocalories: value, age: age)
    }

    /// `nil` without a basal metabolic rate.
    func energy(at now: Date = .now) -> EnergyUse? {
        guard let profile = settings.bmrProfile, let age = profile.birth.age(at: now), let measurement else { return nil }
        let rows = ActivityLevel.allCases.compactMap { level -> EnergyUse.Row? in
            guard let factor = level.factor(age: age),
                let value = settings.bmrEquation.totalKilocalories(
                    for: measurement, age: age, sex: profile.sex, activity: level)
            else { return nil }
            return EnergyUse.Row(level: level, factor: formatter.factor(factor), kilocalories: value)
        }
        // From age 75 there is no "high" level, so the one below it takes over.
        let selected = rows.first { $0.level == settings.activityLevel } ?? rows.last
        guard let selected else { return nil }
        return EnergyUse(selected: selected, others: rows.filter { $0 != selected })
    }
}
