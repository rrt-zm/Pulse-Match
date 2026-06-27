import Foundation

enum ThemeUnlock: Codable, Hashable {
    case free
    case currency(Int)
    case achievement(String)

    var isFree: Bool {
        if case .free = self { return true }
        return false
    }
}

struct ThemePalette: Codable, Hashable {
    var red: String
    var blue: String
    var green: String
    var yellow: String
    var background: [String]
    var coreGlow: String
    var accent: String
    var grid: String
    var trail: String

    func hex(for color: PulseColor) -> String {
        switch color {
        case .red: return red
        case .blue: return blue
        case .green: return green
        case .yellow: return yellow
        }
    }
}

struct ThemeDefinition: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var tagline: String
    var palette: ThemePalette
    var unlock: ThemeUnlock

    static let catalog: [ThemeDefinition] = [
        ThemeDefinition(
            id: "synthwave",
            name: "Synthwave",
            tagline: "The classic neon horizon",
            palette: ThemePalette(
                red: "#FF2E63", blue: "#3CB4FF", green: "#3CFF8E", yellow: "#FFE03C",
                background: ["#0B0420", "#1A0633"], coreGlow: "#FF53C9",
                accent: "#FF53C9", grid: "#5A2A8A", trail: "#FF8AE2"),
            unlock: .free),
        ThemeDefinition(
            id: "aurora",
            name: "Aurora",
            tagline: "Frozen polar light",
            palette: ThemePalette(
                red: "#FF6B8B", blue: "#4FE3FF", green: "#5BFFB0", yellow: "#EFFF7A",
                background: ["#01161E", "#04364A"], coreGlow: "#4FE3FF",
                accent: "#64FFDA", grid: "#1B6E73", trail: "#9CFFE8"),
            unlock: .currency(120)),
        ThemeDefinition(
            id: "ember",
            name: "Ember",
            tagline: "Molten arcade heat",
            palette: ThemePalette(
                red: "#FF4D2E", blue: "#FF9F1C", green: "#FFD23F", yellow: "#FFF07A",
                background: ["#1A0500", "#330A02"], coreGlow: "#FF6B2E",
                accent: "#FF8B3D", grid: "#7A2E12", trail: "#FFB37A"),
            unlock: .currency(260)),
        ThemeDefinition(
            id: "vapor",
            name: "Vapor",
            tagline: "Soft pastel circuitry",
            palette: ThemePalette(
                red: "#FF8FCF", blue: "#8FB8FF", green: "#9CFFD9", yellow: "#FFF6A0",
                background: ["#13072B", "#241047"], coreGlow: "#C58BFF",
                accent: "#C58BFF", grid: "#503A86", trail: "#E0B8FF"),
            unlock: .currency(420)),
        ThemeDefinition(
            id: "toxic",
            name: "Toxic",
            tagline: "Hazard-grade glow",
            palette: ThemePalette(
                red: "#FF3D6E", blue: "#39E0FF", green: "#9BFF1F", yellow: "#E6FF2E",
                background: ["#06140A", "#0C2412"], coreGlow: "#9BFF1F",
                accent: "#B6FF3D", grid: "#2C5A1E", trail: "#D6FF7A"),
            unlock: .achievement("streak_master")),
        ThemeDefinition(
            id: "monochrome",
            name: "Mono Pulse",
            tagline: "Pure signal, earned the hard way",
            palette: ThemePalette(
                red: "#FF5577", blue: "#88AAFF", green: "#88FFCC", yellow: "#FFE988",
                background: ["#050608", "#101218"], coreGlow: "#E8ECFF",
                accent: "#E8ECFF", grid: "#2A2E3A", trail: "#FFFFFF"),
            unlock: .achievement("survivor")),
        ThemeDefinition(
            id: "infrared",
            name: "Infrared",
            tagline: "Reserved for daily devotees",
            palette: ThemePalette(
                red: "#FF1F4B", blue: "#FF6F91", green: "#FFB13C", yellow: "#FFE45E",
                background: ["#16000A", "#2A0014"], coreGlow: "#FF1F4B",
                accent: "#FF4D6D", grid: "#5C1230", trail: "#FF9DB4"),
            unlock: .achievement("daily_devotee")),
        ThemeDefinition(
            id: "deepsea",
            name: "Deep Current",
            tagline: "For the relentless",
            palette: ThemePalette(
                red: "#FF5C8A", blue: "#2D8CFF", green: "#2BE6C8", yellow: "#7CF2FF",
                background: ["#00070F", "#001426"], coreGlow: "#2D8CFF",
                accent: "#2BE6C8", grid: "#10405C", trail: "#86E8FF"),
            unlock: .achievement("marathoner")),
    ]

    static func definition(for id: String) -> ThemeDefinition {
        catalog.first(where: { $0.id == id }) ?? catalog[0]
    }
}
