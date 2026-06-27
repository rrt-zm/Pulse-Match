import Foundation

struct PlayerProfile: Codable {
    var schemaVersion: Int = 1
    var currency: Int = 0
    var unlockedThemeIDs: [String] = ["synthwave"]
    var settings = GameSettings()
    var records: [String: ModeRecord] = [:]
    var stats = LifetimeStats()
    var achievements: [String: AchievementProgress] = [:]
    var history: [RunResult] = []

    var dailyMissionDayKey: String = ""
    var dailyMissionIDs: [String] = []
    var missionProgress: [String: MissionProgress] = [:]

    var dailyCompletions: Int = 0
    var modifierClears: Int = 0
    var lastDailyClearedDay: String = ""
    var dailyBestByDay: [String: Int] = [:]

    func record(for modeID: String) -> ModeRecord {
        records[modeID] ?? ModeRecord()
    }

    func isThemeUnlocked(_ id: String) -> Bool {
        unlockedThemeIDs.contains(id)
    }

    static let historyLimit = 40
}
