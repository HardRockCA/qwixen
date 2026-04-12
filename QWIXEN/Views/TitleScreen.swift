import SwiftUI

struct TitleScreen: View {
    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        ZStack {
            theme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Logo
                HStack(spacing: 0) {
                    Text("QWI")
                        .font(.system(size: 40, weight: .heavy))
                        .foregroundColor(theme.t1)
                    Text("XEN")
                        .font(.system(size: 40, weight: .heavy))
                        .foregroundColor(GameColors.accent)
                }
                .tracking(4)
                .padding(.bottom, 10)

                // Subtitle
                Text("Daily word puzzles.\nA new set every day.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(theme.t3)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .tracking(0.4)
                    .padding(.bottom, 36)

                // Game pills
                VStack(spacing: 6) {
                    ForEach(allGames, id: \.rawValue) { game in
                        gamePill(game)
                    }
                }
                .frame(maxWidth: 300)
                .padding(.bottom, 36)

                // Start button
                Button(action: { state.dismissTitleScreen() }) {
                    Text("Start Playing")
                        .font(.system(size: 14, weight: .bold))
                        .tracking(0.8)
                        .foregroundColor(GameColors.accent)
                        .frame(maxWidth: 300)
                        .frame(height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(GameColors.accent, lineWidth: 2)
                        )
                }

                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }

    // All 8 games for display
    private var allGames: [GameType] {
        [.clue, .ghost, .faux, .bond, .grid, .link, .flip, .prism]
    }

    private func gamePill(_ game: GameType) -> some View {
        HStack(spacing: 14) {
            Circle()
                .fill(game.color)
                .frame(width: 8, height: 8)

            HStack(spacing: 6) {
                Text(game.label)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundColor(theme.t2)

                if [GameType.grid, .link, .flip, .prism].contains(game) {
                    Text("Q+")
                        .font(.system(size: 12, weight: .heavy))
                        .tracking(0.4)
                        .foregroundColor(GameColors.accent)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .fill(GameColors.accent.opacity(0.12))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(GameColors.accent.opacity(0.25), lineWidth: 1)
                        )
                }
            }
            .frame(minWidth: 52, alignment: .leading)

            Text(game.pillDescription)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(theme.t3)

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(theme.surface)
        )
    }
}
