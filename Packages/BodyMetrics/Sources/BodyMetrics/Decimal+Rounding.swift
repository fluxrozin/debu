import Foundation

extension Decimal {
    /// Halves round away from zero. Explicit because format styles default to half-even.
    func roundedHalfUp(scale: Int) -> Decimal {
        applyingToMagnitude(.plain, scale: scale)
    }

    func truncated(scale: Int) -> Decimal {
        applyingToMagnitude(.down, scale: scale)
    }

    private func applyingToMagnitude(_ mode: NSDecimalNumber.RoundingMode, scale: Int) -> Decimal {
        var source = magnitude
        var result = Decimal()
        NSDecimalRound(&result, &source, scale, mode)
        return self < 0 && result != 0 ? -result : result
    }
}
