import Foundation

enum GameMode: Hashable, Identifiable {
    case endless
    case daily
    case practice
    case challenge(GameModifier)

    var id: String {
        switch self {
        case .endless: return "endless"
        case .daily: return "daily"
        case .practice: return "practice"
        case .challenge(let modifier): return "challenge.\(modifier.rawValue)"
        }
    }

    var title: String {
        switch self {
        case .endless: return "Endless"
        case .daily: return "Daily Challenge"
        case .practice: return "Warmup"
        case .challenge(let modifier): return modifier.title
        }
    }

    var subtitle: String {
        switch self {
        case .endless: return "Survive as long as you can"
        case .daily: return "A fixed seeded run, new every day"
        case .practice: return "Calm, no fail, find your rhythm"
        case .challenge(let modifier): return modifier.subtitle
        }
    }

    var glyph: String {
        switch self {
        case .endless: return "infinity"
        case .daily: return "calendar"
        case .practice: return "leaf.fill"
        case .challenge(let modifier): return modifier.glyph
        }
    }

    var isScored: Bool {
        switch self {
        case .practice: return false
        default: return true
        }
    }

    var canFail: Bool {
        switch self {
        case .practice: return false
        default: return true
        }
    }

    var recordKey: String { id }
}
