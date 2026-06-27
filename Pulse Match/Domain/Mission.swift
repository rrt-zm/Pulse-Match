import Foundation

enum MissionKind: String, Codable {
    case runSurvival
    case runStreak
    case runScore
    case cumulativeMatches
    case cumulativeRuns
    case dailyClear
    case modifierClear
}

struct MissionDefinition: Identifiable, Hashable {
    var id: String
    var title: String
    var detail: String
    var glyph: String
    var kind: MissionKind
    var target: Int
    var reward: Int
    var requiredModifier: GameModifier?

    init(id: String, title: String, detail: String, glyph: String, kind: MissionKind, target: Int, reward: Int, requiredModifier: GameModifier? = nil) {
        self.id = id
        self.title = title
        self.detail = detail
        self.glyph = glyph
        self.kind = kind
        self.target = target
        self.reward = reward
        self.requiredModifier = requiredModifier
    }

    static let pool: [MissionDefinition] = [
        MissionDefinition(id: "survive_45", title: "Hold The Line", detail: "Survive 45 seconds in any run", glyph: "stopwatch", kind: .runSurvival, target: 45, reward: 30),
        MissionDefinition(id: "survive_70", title: "Endurance", detail: "Survive 70 seconds in any run", glyph: "stopwatch.fill", kind: .runSurvival, target: 70, reward: 55),
        MissionDefinition(id: "streak_12", title: "On A Roll", detail: "Reach a x12 streak", glyph: "flame", kind: .runStreak, target: 12, reward: 35),
        MissionDefinition(id: "streak_18", title: "Untouchable", detail: "Reach a x18 streak", glyph: "flame.fill", kind: .runStreak, target: 18, reward: 60),
        MissionDefinition(id: "score_1500", title: "Charged Up", detail: "Score 1500 in a single run", glyph: "bolt", kind: .runScore, target: 1500, reward: 30),
        MissionDefinition(id: "score_3000", title: "Overdrive", detail: "Score 3000 in a single run", glyph: "bolt.fill", kind: .runScore, target: 3000, reward: 55),
        MissionDefinition(id: "matches_150", title: "Match Maker", detail: "Tap 150 matches across runs", glyph: "circle.hexagongrid.fill", kind: .cumulativeMatches, target: 150, reward: 40),
        MissionDefinition(id: "runs_5", title: "Persistence", detail: "Play 5 runs", glyph: "arrow.clockwise", kind: .cumulativeRuns, target: 5, reward: 25),
        MissionDefinition(id: "daily_clear", title: "Daily Discipline", detail: "Reach 60s in today's Daily", glyph: "calendar.badge.clock", kind: .dailyClear, target: 60, reward: 50),
        MissionDefinition(id: "inversion_clear", title: "Mind Bender", detail: "Survive 40s with Inversion active", glyph: "arrow.triangle.2.circlepath", kind: .modifierClear, target: 40, reward: 60, requiredModifier: .inversion),
        MissionDefinition(id: "chameleon_clear", title: "Color Tracker", detail: "Survive 40s with Chameleon active", glyph: "lizard.fill", kind: .modifierClear, target: 40, reward: 50, requiredModifier: .chameleon),
    ]

    static func definition(for id: String) -> MissionDefinition? {
        pool.first(where: { $0.id == id })
    }
}

struct MissionProgress: Codable, Hashable, Identifiable {
    var id: String
    var current: Int
    var completed: Bool
    var claimed: Bool
}
