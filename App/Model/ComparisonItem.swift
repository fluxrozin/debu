import BodyMetrics
import Foundation

enum ComparisonItem: Equatable, Identifiable {
    case current
    case best(weightKg: Decimal)
    case reference(WeightReference)

    var id: String {
        switch self {
        case .current: "current"
        case .best: "best"
        case .reference(let reference): reference.id.rawValue
        }
    }
}

extension DashboardModel {
    /// Heaviest first. Without a height the references have no weight, so the catalog order is used.
    var comparisonItems: [ComparisonItem] {
        let references = WeightReferenceCatalog.all
            .filter { settings.showsNonMedicalReferences || $0.kind != .nonMedical }
            .map(ComparisonItem.reference)
        // On equal weights the user's own values come first.
        let items = [.current] + (settings.bestWeightKg.map { [.best(weightKg: $0)] } ?? []) + references
        guard let heightCm else { return items }

        func weight(_ item: ComparisonItem) -> Decimal? {
            switch item {
            case .current: measurement?.weightKg
            case .best(let weightKg): weightKg
            case .reference(let reference): reference.weightKg(heightCm: heightCm)
            }
        }
        // An unknown current weight stays on top.
        return items.enumerated().sorted { first, second in
            switch (weight(first.element), weight(second.element)) {
            case (let a?, let b?) where a != b: a > b
            case (nil, .some): true
            case (.some, nil): false
            default: first.offset < second.offset
            }
        }.map(\.element)
    }
}
