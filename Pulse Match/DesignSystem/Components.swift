import SwiftUI

struct NeonButton: View {
    var title: String
    var systemImage: String?
    var theme: ResolvedTheme
    var prominent: Bool = true
    var action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button {
            UIHaptic.tap()
            action()
        } label: {
            HStack(spacing: Tokens.spacingS) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.heading(18))
                }
                Text(title)
                    .font(.heading(19))
            }
            .foregroundStyle(prominent ? Color.black : Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: Tokens.cornerMedium, style: .continuous)
                    .fill(prominent
                          ? AnyShapeStyle(LinearGradient(colors: [theme.accent, theme.coreGlow], startPoint: .topLeading, endPoint: .bottomTrailing))
                          : AnyShapeStyle(Tokens.panelFillStrong))
                    .overlay(
                        RoundedRectangle(cornerRadius: Tokens.cornerMedium, style: .continuous)
                            .stroke(theme.accent.opacity(prominent ? 0 : 0.6), lineWidth: 1.2)
                    )
            )
            .neonGlow(theme.accent, radius: prominent ? 16 : 8, intensity: prominent ? 1 : 0.5)
            .scaleEffect(pressed ? 0.96 : 1)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeOut(duration: 0.12)) { pressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { pressed = false } }
        )
    }
}

struct IconButton: View {
    var systemImage: String
    var theme: ResolvedTheme
    var action: () -> Void

    var body: some View {
        Button {
            UIHaptic.tap()
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.heading(18))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(
                    Circle()
                        .fill(Tokens.panelFillStrong)
                        .overlay(Circle().stroke(theme.accent.opacity(0.4), lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
    }
}

struct NeonPanel<Content: View>: View {
    var theme: ResolvedTheme
    var corner: CGFloat = Tokens.cornerLarge
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(Tokens.spacingM)
            .background(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(Tokens.panelFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .stroke(
                                LinearGradient(colors: [theme.accent.opacity(0.4), .clear], startPoint: .top, endPoint: .bottom),
                                lineWidth: 1)
                    )
            )
    }
}

struct SectionHeader: View {
    var title: String
    var theme: ResolvedTheme
    var systemImage: String?

    var body: some View {
        HStack(spacing: Tokens.spacingS) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.heading(15))
                    .foregroundStyle(theme.accent)
            }
            Text(title.uppercased())
                .font(.heading(14))
                .tracking(2)
                .foregroundStyle(Tokens.textSecondary)
            Rectangle()
                .fill(LinearGradient(colors: [theme.accent.opacity(0.5), .clear], startPoint: .leading, endPoint: .trailing))
                .frame(height: 1)
        }
    }
}

struct ProgressTrack: View {
    var value: Double
    var theme: ResolvedTheme
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(LinearGradient(colors: [theme.accent, theme.coreGlow], startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(0, min(1, value)) * geo.size.width)
                    .neonGlow(theme.accent, radius: 6)
            }
        }
        .frame(height: height)
    }
}

struct CurrencyBadge: View {
    var amount: Int
    var theme: ResolvedTheme

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "bolt.fill")
                .font(.body(13))
                .foregroundStyle(theme.yellow)
            Text("\(amount)")
                .font(.numeric(16))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            Capsule().fill(Tokens.panelFillStrong)
                .overlay(Capsule().stroke(theme.yellow.opacity(0.4), lineWidth: 1))
        )
    }
}

struct PillTag: View {
    var text: String
    var systemImage: String?
    var color: Color

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.body(11))
            }
            Text(text)
                .font(.body(12))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule().fill(color.opacity(0.14))
                .overlay(Capsule().stroke(color.opacity(0.4), lineWidth: 1))
        )
    }
}
