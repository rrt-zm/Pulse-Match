import SwiftUI

struct MissionRow: View {
    var definition: MissionDefinition
    var progress: MissionProgress
    var theme: ResolvedTheme

    private var fraction: Double {
        guard definition.target > 0 else { return 0 }
        return min(1, Double(progress.current) / Double(definition.target))
    }

    var body: some View {
        HStack(spacing: Tokens.spacingS) {
            Image(systemName: progress.completed ? "checkmark.seal.fill" : definition.glyph)
                .font(.heading(18))
                .foregroundStyle(progress.completed ? theme.green : theme.accent)
                .frame(width: 42, height: 42)
                .background(Circle().fill(Tokens.panelFillStrong))
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(definition.title)
                        .font(.heading(15))
                        .foregroundStyle(.white)
                    Spacer()
                    HStack(spacing: 4) {
                        Image(systemName: "bolt.fill")
                            .font(.body(10))
                        Text("\(definition.reward)")
                            .font(.numeric(13))
                    }
                    .foregroundStyle(theme.yellow)
                }
                Text(definition.detail)
                    .font(.body(12))
                    .foregroundStyle(Tokens.textSecondary)
                HStack(spacing: Tokens.spacingS) {
                    ProgressTrack(value: fraction, theme: theme, height: 7)
                    Text("\(min(progress.current, definition.target))/\(definition.target)")
                        .font(.numeric(11))
                        .foregroundStyle(Tokens.textFaint)
                }
            }
        }
        .padding(Tokens.spacingS)
        .panelBackground(theme)
    }
}

struct MissionsView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.theme) private var theme

    private var completedCount: Int {
        store.missions.filter { $0.progress.completed }.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.spacingM) {
                header
                ForEach(store.missions, id: \.definition.id) { item in
                    MissionRow(definition: item.definition, progress: item.progress, theme: theme)
                }
                Text("Missions refresh every day at midnight. Rewards are granted automatically when completed.")
                    .font(.body(12))
                    .foregroundStyle(Tokens.textFaint)
                    .padding(.top, Tokens.spacingS)
            }
            .padding(Tokens.spacingM)
            .padding(.bottom, Tokens.spacingXL)
        }
        .scrollIndicators(.hidden)
        .navigationTitle("Missions")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        NeonPanel(theme: theme) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Missions")
                        .font(.heading(20))
                        .foregroundStyle(.white)
                    Text("\(completedCount) of \(store.missions.count) complete")
                        .font(.body(13))
                        .foregroundStyle(Tokens.textSecondary)
                }
                Spacer()
                RingGauge(
                    value: store.missions.isEmpty ? 0 : Double(completedCount) / Double(store.missions.count),
                    theme: theme,
                    label: "done",
                    detail: "\(completedCount)")
                    .frame(width: 64, height: 64)
            }
        }
    }
}
