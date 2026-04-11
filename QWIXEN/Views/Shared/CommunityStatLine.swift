import SwiftUI

/// Shows "Better than X% of players" after completing a puzzle.
/// Fetches community stats from CloudKit on appear.
struct CommunityStatLine: View {
    @EnvironmentObject var state: GameState
    let game: GameType

    @State private var statText: String?
    @State private var hasFetched = false

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        Group {
            if let text = statText {
                Text(text)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(theme.t3)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
            }
        }
        .onAppear {
            guard !hasFetched, !state.isArchiveMode else { return }
            hasFetched = true
            let guesses = state.results[game.rawValue] ?? 0
            CommunityStatsManager.shared.fetchStats(
                game: game.rawValue,
                dayIndex: state.dayIndex,
                playerGuesses: guesses
            ) { text in
                withAnimation(.easeIn(duration: 0.3)) {
                    statText = text
                }
            }
        }
    }
}
