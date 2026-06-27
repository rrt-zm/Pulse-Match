import CoreGraphics
import Foundation

struct GameBalance {
    var baseSpawnInterval: Double = 1.35
    var minSpawnInterval: Double = 0.42
    var spawnRampSeconds: Double = 95

    var basePulseSpeed: Double = 0.30
    var maxPulseSpeed: Double = 0.86
    var speedRampSeconds: Double = 80

    var baseCoreCadence: Double = 3.4
    var minCoreCadence: Double = 1.35
    var cadenceRampSeconds: Double = 90

    var coreShiftTelegraph: Double = 0.7
    var hitRadiusFraction: CGFloat = 0.085
    var failRadiusFraction: CGFloat = 0.052
    var pulseRadiusFraction: CGFloat = 0.044
    var coreRadiusFraction: CGFloat = 0.11

    var matchProbability: Double = 0.52

    var baseHitScore: Int = 10
    var lateWindowBonus: Int = 8
    var lateWindowFraction: Double = 0.18
    var streakStep: Int = 5
    var maxStreakMultiplier: Int = 12
    var survivalScorePerSecond: Double = 6

    var currencyPerHundredScore: Double = 0.65
    var currencyPerSurvivalSecond: Double = 0.5

    static let standard = GameBalance()

    func spawnInterval(at time: Double) -> Double {
        let t = min(1, time / spawnRampSeconds)
        let eased = t * t
        return baseSpawnInterval - (baseSpawnInterval - minSpawnInterval) * eased
    }

    func pulseSpeed(at time: Double) -> Double {
        let t = min(1, time / speedRampSeconds)
        let eased = 1 - pow(1 - t, 2)
        return basePulseSpeed + (maxPulseSpeed - basePulseSpeed) * eased
    }

    func coreCadence(at time: Double) -> Double {
        let t = min(1, time / cadenceRampSeconds)
        return baseCoreCadence - (baseCoreCadence - minCoreCadence) * t
    }

    func difficultyFraction(at time: Double) -> Double {
        min(1, time / speedRampSeconds)
    }
}
