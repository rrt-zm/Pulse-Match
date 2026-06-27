import SwiftUI

@Observable
@MainActor
final class GameStore {
    private(set) var profile: PlayerProfile
    let haptics: HapticsService
    let audio: AudioService
    private let save = SaveService()

    var lastDigest: RunDigest?

    init() {
        let service = SaveService()
        var loaded = service.load()
        ProgressionEngine.ensureDailyMissions(in: &loaded, date: Date())
        var digest = RunDigest()
        ProgressionEngine.evaluateAchievements(in: &loaded, digest: &digest)
        profile = loaded
        haptics = HapticsService()
        audio = AudioService()
        syncServices()
        save.save(profile)
    }

    var settings: GameSettings { profile.settings }
    var currency: Int { profile.currency }

    var equippedTheme: ThemeDefinition {
        ThemeDefinition.definition(for: profile.settings.equippedThemeID)
    }

    func syncServices() {
        haptics.update(intensity: profile.settings.hapticsIntensity)
        audio.update(soundEnabled: profile.settings.soundEnabled, musicEnabled: profile.settings.musicEnabled)
    }

    func persist() {
        save.save(profile)
    }

    func refreshDaily() {
        ProgressionEngine.ensureDailyMissions(in: &profile, date: Date())
        persist()
    }

    func configuration(for mode: GameMode) -> RunConfiguration {
        switch mode {
        case .endless:
            return .endless(seed: UInt64.random(in: 1...UInt64.max))
        case .daily:
            return .daily(for: Date())
        case .practice:
            return .practice()
        case .challenge(let modifier):
            return .challenge(modifier, seed: UInt64.random(in: 1...UInt64.max))
        }
    }

    @discardableResult
    func finishRun(_ result: RunResult) -> RunDigest {
        let digest = ProgressionEngine.apply(result: result, to: &profile, date: Date())
        lastDigest = digest
        persist()
        return digest
    }

    func equip(themeID: String) {
        guard profile.unlockedThemeIDs.contains(themeID) else { return }
        profile.settings.equippedThemeID = themeID
        persist()
    }

    @discardableResult
    func purchase(_ theme: ThemeDefinition) -> Bool {
        guard !profile.unlockedThemeIDs.contains(theme.id) else { return false }
        guard case .currency(let cost) = theme.unlock, profile.currency >= cost else { return false }
        profile.currency -= cost
        profile.unlockedThemeIDs.append(theme.id)
        var digest = RunDigest()
        ProgressionEngine.evaluateAchievements(in: &profile, digest: &digest)
        profile.settings.equippedThemeID = theme.id
        persist()
        return true
    }

    func setSound(_ enabled: Bool) {
        profile.settings.soundEnabled = enabled
        audio.update(soundEnabled: enabled, musicEnabled: profile.settings.musicEnabled)
        persist()
    }

    func setMusic(_ enabled: Bool) {
        profile.settings.musicEnabled = enabled
        audio.update(soundEnabled: profile.settings.soundEnabled, musicEnabled: enabled)
        persist()
    }

    func setHaptics(_ intensity: HapticsIntensity) {
        profile.settings.hapticsIntensity = intensity
        haptics.update(intensity: intensity)
        persist()
    }

    func setReducedMotion(_ value: Bool) {
        profile.settings.reducedMotion = value
        persist()
    }

    func setColorBlindAssist(_ value: Bool) {
        profile.settings.colorBlindAssist = value
        persist()
    }

    func markTutorialSeen() {
        guard !profile.settings.tutorialSeen else { return }
        profile.settings.tutorialSeen = true
        persist()
    }

    func resetTutorial() {
        profile.settings.tutorialSeen = false
        persist()
    }

    func resetProgress() {
        let keepSettings = profile.settings
        var fresh = PlayerProfile()
        fresh.settings = keepSettings
        fresh.settings.equippedThemeID = "synthwave"
        fresh.unlockedThemeIDs = ["synthwave"]
        ProgressionEngine.ensureDailyMissions(in: &fresh, date: Date())
        var digest = RunDigest()
        ProgressionEngine.evaluateAchievements(in: &fresh, digest: &digest)
        profile = fresh
        syncServices()
        persist()
    }

    var missions: [(definition: MissionDefinition, progress: MissionProgress)] {
        profile.dailyMissionIDs.compactMap { id in
            guard let definition = MissionDefinition.definition(for: id) else { return nil }
            let progress = profile.missionProgress[id] ?? MissionProgress(id: id, current: 0, completed: false, claimed: false)
            return (definition, progress)
        }
    }

    var achievements: [(definition: AchievementDefinition, progress: AchievementProgress)] {
        AchievementDefinition.catalog.map { definition in
            let progress = profile.achievements[definition.id] ?? AchievementProgress(id: definition.id, unlocked: false, unlockedAt: nil, current: 0)
            return (definition, progress)
        }
    }

    var unlockedAchievementCount: Int {
        profile.achievements.values.filter { $0.unlocked }.count
    }

    func isUnlocked(theme: ThemeDefinition) -> Bool {
        profile.unlockedThemeIDs.contains(theme.id)
    }

    func record(for mode: GameMode) -> ModeRecord {
        profile.record(for: mode.recordKey)
    }

    var hasSeenTutorial: Bool { profile.settings.tutorialSeen }

    var dailyCleared: Bool {
        profile.lastDailyClearedDay == DailySeed.dayKey(for: Date())
    }

    var dailyBestToday: Int {
        profile.dailyBestByDay[DailySeed.dayKey(for: Date())] ?? 0
    }
}
