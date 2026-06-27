import Foundation

enum HapticsIntensity: String, Codable, CaseIterable, Identifiable {
    case off
    case soft
    case full

    var id: String { rawValue }

    var label: String {
        switch self {
        case .off: return "Off"
        case .soft: return "Soft"
        case .full: return "Full"
        }
    }

    var scale: Double {
        switch self {
        case .off: return 0
        case .soft: return 0.55
        case .full: return 1
        }
    }
}

struct GameSettings: Codable, Hashable {
    var soundEnabled: Bool = true
    var musicEnabled: Bool = true
    var hapticsIntensity: HapticsIntensity = .full
    var reducedMotion: Bool = false
    var colorBlindAssist: Bool = false
    var equippedThemeID: String = "synthwave"
    var tutorialSeen: Bool = false
}
