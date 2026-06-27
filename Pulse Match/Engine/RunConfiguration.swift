import Foundation

struct RunConfiguration {
    var mode: GameMode
    var fixedModifiers: [GameModifier]
    var progressiveModifiers: Bool
    var seed: UInt64
    var canFail: Bool
    var isScored: Bool
    var dayKey: String?

    static func endless(seed: UInt64) -> RunConfiguration {
        RunConfiguration(mode: .endless, fixedModifiers: [], progressiveModifiers: true, seed: seed, canFail: true, isScored: true, dayKey: nil)
    }

    static func practice() -> RunConfiguration {
        RunConfiguration(mode: .practice, fixedModifiers: [], progressiveModifiers: false, seed: 777, canFail: false, isScored: false, dayKey: nil)
    }

    static func challenge(_ modifier: GameModifier, seed: UInt64) -> RunConfiguration {
        RunConfiguration(mode: .challenge(modifier), fixedModifiers: [modifier], progressiveModifiers: false, seed: seed, canFail: true, isScored: true, dayKey: nil)
    }

    static func daily(for date: Date) -> RunConfiguration {
        let seed = DailySeed.value(for: date)
        var rng = SeededGenerator(seed: seed)
        let pool = GameModifier.allCases
        var chosen: [GameModifier] = []
        let count = 2 + Int(rng.next(upperBound: 2))
        var available = pool
        for _ in 0..<count where !available.isEmpty {
            let index = Int(rng.next(upperBound: UInt64(available.count)))
            chosen.append(available.remove(at: index))
        }
        return RunConfiguration(mode: .daily, fixedModifiers: chosen, progressiveModifiers: false, seed: seed, canFail: true, isScored: true, dayKey: DailySeed.dayKey(for: date))
    }

    var allModifiers: [GameModifier] {
        progressiveModifiers ? GameModifier.endlessOrder : fixedModifiers
    }
}
