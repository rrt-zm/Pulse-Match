import Foundation

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func next(upperBound: UInt64) -> UInt64 {
        guard upperBound > 1 else { return 0 }
        let range = UInt64.max - UInt64.max % upperBound
        var value = next()
        while value >= range {
            value = next()
        }
        return value % upperBound
    }

    mutating func double() -> Double {
        Double(next() >> 11) * (1.0 / 9007199254740992.0)
    }

    mutating func double(in range: ClosedRange<Double>) -> Double {
        range.lowerBound + double() * (range.upperBound - range.lowerBound)
    }

    mutating func bool(probability: Double) -> Bool {
        double() < probability
    }
}

enum DailySeed {
    static func value(for date: Date) -> UInt64 {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = UInt64(components.year ?? 2026)
        let month = UInt64(components.month ?? 1)
        let day = UInt64(components.day ?? 1)
        return year &* 10000 &+ month &* 100 &+ day &+ 0xA24BAED4963EE407
    }

    static func dayKey(for date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }
}
