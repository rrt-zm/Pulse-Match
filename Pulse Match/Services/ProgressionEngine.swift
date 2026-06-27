import Foundation

struct RunDigest {
    var currencyEarned: Int = 0
    var bestScoreBeaten: Bool = false
    var longestSurvivalBeaten: Bool = false
    var bestStreakBeaten: Bool = false
    var completedMissions: [MissionDefinition] = []
    var unlockedAchievements: [AchievementDefinition] = []
    var unlockedThemes: [ThemeDefinition] = []
}

enum ProgressionEngine {
    static func dailyMissionIDs(for date: Date) -> [String] {
        var rng = SeededGenerator(seed: DailySeed.value(for: date) &+ 991)
        var pool = MissionDefinition.pool
        var chosen: [String] = []
        for _ in 0..<3 where !pool.isEmpty {
            let index = Int(rng.next(upperBound: UInt64(pool.count)))
            chosen.append(pool.remove(at: index).id)
        }
        return chosen
    }

    static func ensureDailyMissions(in profile: inout PlayerProfile, date: Date) {
        let key = DailySeed.dayKey(for: date)
        guard profile.dailyMissionDayKey != key else { return }
        profile.dailyMissionDayKey = key
        profile.dailyMissionIDs = dailyMissionIDs(for: date)
        var fresh: [String: MissionProgress] = [:]
        for id in profile.dailyMissionIDs {
            fresh[id] = MissionProgress(id: id, current: 0, completed: false, claimed: false)
        }
        profile.missionProgress = fresh
    }

    static func apply(result: RunResult, to profile: inout PlayerProfile, date: Date) -> RunDigest {
        var digest = RunDigest()
        ensureDailyMissions(in: &profile, date: date)

        profile.currency += result.currency
        digest.currencyEarned = result.currency

        var record = profile.record(for: result.modeID)
        if result.score > record.bestScore { record.bestScore = result.score; digest.bestScoreBeaten = result.modeID == GameMode.endless.recordKey }
        if result.survival > record.longestSurvival { record.longestSurvival = result.survival; digest.longestSurvivalBeaten = true }
        if result.bestStreak > record.bestStreak { record.bestStreak = result.bestStreak; digest.bestStreakBeaten = true }
        record.runs += 1
        profile.records[result.modeID] = record

        profile.stats.absorb(result)

        if result.modeID == GameMode.daily.recordKey {
            let dayKey = DailySeed.dayKey(for: date)
            profile.dailyBestByDay[dayKey] = max(profile.dailyBestByDay[dayKey] ?? 0, result.score)
            if result.survival >= 45 && profile.lastDailyClearedDay != dayKey {
                profile.lastDailyClearedDay = dayKey
                profile.dailyCompletions += 1
            }
        }

        if result.modeID.hasPrefix("challenge.") && result.survival >= 40 {
            profile.modifierClears += 1
        }

        applyMissions(result: result, to: &profile, digest: &digest)
        evaluateAchievements(in: &profile, digest: &digest)

        profile.history.insert(result, at: 0)
        if profile.history.count > PlayerProfile.historyLimit {
            profile.history.removeLast(profile.history.count - PlayerProfile.historyLimit)
        }
        return digest
    }

    private static func applyMissions(result: RunResult, to profile: inout PlayerProfile, digest: inout RunDigest) {
        for id in profile.dailyMissionIDs {
            guard let definition = MissionDefinition.definition(for: id) else { continue }
            var progress = profile.missionProgress[id] ?? MissionProgress(id: id, current: 0, completed: false, claimed: false)
            if progress.completed {
                profile.missionProgress[id] = progress
                continue
            }
            switch definition.kind {
            case .runSurvival:
                progress.current = max(progress.current, Int(result.survival))
            case .runStreak:
                progress.current = max(progress.current, result.bestStreak)
            case .runScore:
                progress.current = max(progress.current, result.score)
            case .cumulativeMatches:
                progress.current += result.matches
            case .cumulativeRuns:
                progress.current += 1
            case .dailyClear:
                if result.modeID == GameMode.daily.recordKey {
                    progress.current = max(progress.current, Int(result.survival))
                }
            case .modifierClear:
                if let modifier = definition.requiredModifier, result.modifiers.contains(modifier) {
                    progress.current = max(progress.current, Int(result.survival))
                }
            }
            if progress.current >= definition.target && !progress.completed {
                progress.completed = true
                progress.claimed = true
                profile.currency += definition.reward
                digest.currencyEarned += definition.reward
                digest.completedMissions.append(definition)
            }
            profile.missionProgress[id] = progress
        }
    }

    static func metricValue(_ metric: AchievementMetric, in profile: PlayerProfile) -> Int {
        switch metric {
        case .totalMatches: return profile.stats.totalMatches
        case .bestStreak: return profile.stats.bestStreakEver
        case .longestRun: return Int(profile.stats.longestRun)
        case .totalRuns: return profile.stats.totalRuns
        case .bestScore: return profile.stats.bestScoreEver
        case .dailyCompletions: return profile.dailyCompletions
        case .themesUnlocked: return profile.unlockedThemeIDs.count
        case .modifierClears: return profile.modifierClears
        case .totalCorrect: return profile.stats.totalCorrect
        }
    }

    @discardableResult
    static func evaluateAchievements(in profile: inout PlayerProfile, digest: inout RunDigest) -> Bool {
        var changed = false
        for _ in 0..<3 {
            var passChanged = false
            for definition in AchievementDefinition.catalog {
                let value = metricValue(definition.metric, in: profile)
                var progress = profile.achievements[definition.id] ?? AchievementProgress(id: definition.id, unlocked: false, unlockedAt: nil, current: 0)
                progress.current = value
                if !progress.unlocked && value >= definition.target {
                    progress.unlocked = true
                    progress.unlockedAt = Date()
                    digest.unlockedAchievements.append(definition)
                    passChanged = true
                    changed = true
                    for theme in ThemeDefinition.catalog where theme.unlock == .achievement(definition.id) {
                        if !profile.unlockedThemeIDs.contains(theme.id) {
                            profile.unlockedThemeIDs.append(theme.id)
                            digest.unlockedThemes.append(theme)
                        }
                    }
                }
                profile.achievements[definition.id] = progress
            }
            if !passChanged { break }
        }
        return changed
    }
}
