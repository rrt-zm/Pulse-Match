import Foundation

enum AchievementMetric: String, Codable {
    case totalMatches
    case bestStreak
    case longestRun
    case totalRuns
    case bestScore
    case dailyCompletions
    case themesUnlocked
    case modifierClears
    case totalCorrect
}

struct AchievementDefinition: Identifiable, Hashable {
    var id: String
    var title: String
    var detail: String
    var glyph: String
    var metric: AchievementMetric
    var target: Int

    static let catalog: [AchievementDefinition] = [
        AchievementDefinition(id: "first_steps", title: "First Pulse", detail: "Finish your first run", glyph: "play.circle.fill", metric: .totalRuns, target: 1),
        AchievementDefinition(id: "century", title: "Century", detail: "Tap 100 matches in total", glyph: "100.circle.fill", metric: .totalMatches, target: 100),
        AchievementDefinition(id: "thousand_taps", title: "In The Zone", detail: "Land 1000 correct taps", glyph: "hand.tap.fill", metric: .totalCorrect, target: 1000),
        AchievementDefinition(id: "streak_master", title: "Streak Master", detail: "Reach a x20 streak", glyph: "flame.fill", metric: .bestStreak, target: 20),
        AchievementDefinition(id: "survivor", title: "Survivor", detail: "Survive 75 seconds in one run", glyph: "timer", metric: .longestRun, target: 75),
        AchievementDefinition(id: "marathoner", title: "Marathoner", detail: "Survive 120 seconds in one run", glyph: "figure.run", metric: .longestRun, target: 120),
        AchievementDefinition(id: "scorer", title: "High Voltage", detail: "Score 5000 in a single run", glyph: "bolt.circle.fill", metric: .bestScore, target: 5000),
        AchievementDefinition(id: "veteran", title: "Veteran", detail: "Complete 40 runs", glyph: "shield.lefthalf.filled", metric: .totalRuns, target: 40),
        AchievementDefinition(id: "daily_devotee", title: "Daily Devotee", detail: "Clear 7 daily challenges", glyph: "calendar.badge.checkmark", metric: .dailyCompletions, target: 7),
        AchievementDefinition(id: "collector", title: "Collector", detail: "Unlock 5 neon themes", glyph: "paintpalette.fill", metric: .themesUnlocked, target: 5),
        AchievementDefinition(id: "modifier_hunter", title: "Twist Hunter", detail: "Clear 10 modifier challenges", glyph: "wand.and.stars", metric: .modifierClears, target: 10),
        AchievementDefinition(id: "matches_master", title: "Pulse Whisperer", detail: "Tap 2500 matches in total", glyph: "waveform.path.ecg", metric: .totalMatches, target: 2500),
    ]
}

struct AchievementProgress: Codable, Hashable {
    var id: String
    var unlocked: Bool
    var unlockedAt: Date?
    var current: Int
}
