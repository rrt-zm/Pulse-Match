import SwiftUI

enum Tokens {
    static let cornerLarge: CGFloat = 28
    static let cornerMedium: CGFloat = 18
    static let cornerSmall: CGFloat = 12
    static let panelStroke: CGFloat = 1.2

    static let spacingXS: CGFloat = 6
    static let spacingS: CGFloat = 12
    static let spacingM: CGFloat = 18
    static let spacingL: CGFloat = 28
    static let spacingXL: CGFloat = 40

    static let panelFill = Color.white.opacity(0.05)
    static let panelFillStrong = Color.white.opacity(0.09)
    static let hairline = Color.white.opacity(0.12)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let textFaint = Color.white.opacity(0.4)
}

extension Font {
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }

    static func heading(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func body(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func numeric(_ size: CGFloat) -> Font {
        .system(size: size, weight: .heavy, design: .rounded).monospacedDigit()
    }
}

extension View {
    func neonGlow(_ color: Color, radius: CGFloat = 12, intensity: Double = 1) -> some View {
        shadow(color: color.opacity(0.65 * intensity), radius: radius)
            .shadow(color: color.opacity(0.35 * intensity), radius: radius * 2)
    }

    func panelBackground(_ theme: ResolvedTheme, fill: Color = Tokens.panelFill, corner: CGFloat = Tokens.cornerMedium) -> some View {
        background(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(fill)
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .stroke(theme.accent.opacity(0.25), lineWidth: Tokens.panelStroke)
                )
        )
    }
}
