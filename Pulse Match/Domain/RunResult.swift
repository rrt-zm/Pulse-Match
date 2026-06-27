import Foundation

struct RunResult: Codable, Identifiable {
    var id: UUID
    var modeID: String
    var modeTitle: String
    var modifiers: [GameModifier]
    var score: Int
    var survival: Double
    var bestStreak: Int
    var matches: Int
    var taps: Int
    var correctTaps: Int
    var currency: Int
    var date: Date
    var matchesByColor: [Int: Int]

    var accuracy: Double {
        guard taps > 0 else { return 0 }
        return Double(correctTaps) / Double(taps)
    }

    init(id: UUID = UUID(),
         modeID: String,
         modeTitle: String,
         modifiers: [GameModifier],
         score: Int,
         survival: Double,
         bestStreak: Int,
         matches: Int,
         taps: Int,
         correctTaps: Int,
         currency: Int,
         date: Date,
         matchesByColor: [Int: Int]) {
        self.id = id
        self.modeID = modeID
        self.modeTitle = modeTitle
        self.modifiers = modifiers
        self.score = score
        self.survival = survival
        self.bestStreak = bestStreak
        self.matches = matches
        self.taps = taps
        self.correctTaps = correctTaps
        self.currency = currency
        self.date = date
        self.matchesByColor = matchesByColor
    }
}

struct ModeRecord: Codable {
    var bestScore: Int = 0
    var longestSurvival: Double = 0
    var bestStreak: Int = 0
    var runs: Int = 0
}

struct LifetimeStats: Codable {
    var totalRuns: Int = 0
    var totalTaps: Int = 0
    var totalCorrect: Int = 0
    var totalMatches: Int = 0
    var bestStreakEver: Int = 0
    var longestRun: Double = 0
    var timePlayed: Double = 0
    var matchesByColor: [Int: Int] = [:]
    var bestScoreEver: Int = 0

    var accuracy: Double {
        guard totalTaps > 0 else { return 0 }
        return Double(totalCorrect) / Double(totalTaps)
    }

    mutating func absorb(_ result: RunResult) {
        totalRuns += 1
        totalTaps += result.taps
        totalCorrect += result.correctTaps
        totalMatches += result.matches
        bestStreakEver = max(bestStreakEver, result.bestStreak)
        longestRun = max(longestRun, result.survival)
        timePlayed += result.survival
        bestScoreEver = max(bestScoreEver, result.score)
        for (key, value) in result.matchesByColor {
            matchesByColor[key, default: 0] += value
        }
    }
}
