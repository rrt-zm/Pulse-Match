import SwiftUI

struct ResolvedTheme: Equatable {
    let id: String
    let red: Color
    let blue: Color
    let green: Color
    let yellow: Color
    let backgroundTop: Color
    let backgroundBottom: Color
    let coreGlow: Color
    let accent: Color
    let grid: Color
    let trail: Color

    init(_ definition: ThemeDefinition) {
        id = definition.id
        red = Color(hex: definition.palette.red)
        blue = Color(hex: definition.palette.blue)
        green = Color(hex: definition.palette.green)
        yellow = Color(hex: definition.palette.yellow)
        backgroundTop = Color(hex: definition.palette.background.first ?? "#0B0420")
        backgroundBottom = Color(hex: definition.palette.background.last ?? "#1A0633")
        coreGlow = Color(hex: definition.palette.coreGlow)
        accent = Color(hex: definition.palette.accent)
        grid = Color(hex: definition.palette.grid)
        trail = Color(hex: definition.palette.trail)
    }

    func color(for pulse: PulseColor) -> Color {
        switch pulse {
        case .red: return red
        case .blue: return blue
        case .green: return green
        case .yellow: return yellow
        }
    }

    var backgroundGradient: LinearGradient {
        LinearGradient(colors: [backgroundTop, backgroundBottom], startPoint: .top, endPoint: .bottom)
    }

    static let synthwave = ResolvedTheme(ThemeDefinition.definition(for: "synthwave"))
}

private struct ResolvedThemeKey: EnvironmentKey {
    static let defaultValue: ResolvedTheme = .synthwave
}

extension EnvironmentValues {
    var theme: ResolvedTheme {
        get { self[ResolvedThemeKey.self] }
        set { self[ResolvedThemeKey.self] = newValue }
    }
}
