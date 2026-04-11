import SwiftUI

struct DetailedStatsView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var stats: QWIXENStats { state.stats }

    var body: some View {
        ZStack {
            theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Handle
                    HStack { Spacer()
                        RoundedRectangle(cornerRadius: 2)
                            .fill(theme.border2)
                            .frame(width: 36, height: 4)
                        Spacer()
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                    // Title
                    Text("DETAILED STATS")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    Text("QWIXEN+")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1)
                        .foregroundColor(GameColors.accent)
                        .padding(.bottom, 20)

                    // All-time record
                    allTimeRecord
                        .padding(.bottom, 24)

                    // Per-game table
                    perGameTable
                        .padding(.bottom, 24)

                    // Best times
                    bestTimesGrid
                        .padding(.bottom, 24)

                    // Close
                    Button(action: { dismiss() }) {
                        Text("CLOSE")
                            .font(.system(size: 13, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(theme.t2)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.surface2)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.border2, lineWidth: 1)
                            )
                    }
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
    }

    // MARK: - All-Time Record
    private var allTimeRecord: some View {
        VStack(spacing: 12) {
            Text("ALL-TIME RECORD")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(theme.t4)

            HStack(spacing: 24) {
                VStack(spacing: 2) {
                    Text("\(stats.won) / \(stats.played)")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.t1)
                    Text("Won / Played")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(theme.t4)
                }

                VStack(spacing: 2) {
                    Text("\(stats.maxStreak)")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.t1)
                    Text("Best Streak")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(theme.t4)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.surface2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(theme.border, lineWidth: 1)
        )
    }

    // MARK: - Per-Game Table
    private var perGameTable: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PER-GAME STATS")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(theme.t4)

            // Header row
            HStack(spacing: 0) {
                Text("GAME")
                    .frame(width: 70, alignment: .leading)
                Text("PLAYED")
                    .frame(maxWidth: .infinity)
                Text("WIN %")
                    .frame(maxWidth: .infinity)
                Text("AVG")
                    .frame(maxWidth: .infinity)
            }
            .font(.system(size: 12, weight: .heavy))
            .foregroundColor(theme.t4)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            // Game rows
            let games: [GameType] = [.clue, .bond, .flip, .prism, .link, .grid]
            ForEach(games) { game in
                let mode = stats.modes[game.rawValue] ?? GameModeStats()
                HStack(spacing: 0) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(game.color)
                            .frame(width: 8, height: 8)
                        Text(game.label)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(theme.t2)
                    }
                    .frame(width: 70, alignment: .leading)

                    Text("\(mode.played)")
                        .frame(maxWidth: .infinity)
                    Text(mode.played > 0 ? "\(mode.winPercent)%" : "--")
                        .frame(maxWidth: .infinity)
                    Text(mode.won > 0 ? String(format: "%.1f", mode.avgGuesses) : "--")
                        .frame(maxWidth: .infinity)
                }
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(theme.t3)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.surface2.opacity(0.5))
                )
            }
        }
    }

    // MARK: - Solve Times
    private var bestTimesGrid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SOLVE TIMES")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(theme.t4)

            let games: [GameType] = [.clue, .bond, .flip, .prism, .link, .grid]
            let columns = [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ]

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(games) { game in
                    let mode = stats.modes[game.rawValue] ?? GameModeStats()
                    VStack(spacing: 4) {
                        Text(game.label)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(game.color)

                        if let best = stats.bestTimes[game.rawValue] {
                            Text(formatTime(best))
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.t1)
                            Text("best")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(theme.t4)
                        } else {
                            Text("--:--")
                                .font(.system(size: 16, weight: .bold, design: .monospaced))
                                .foregroundColor(theme.t4)
                            Text("best")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(theme.t4)
                        }

                        if mode.avgTime > 0 {
                            Text(formatTime(mode.avgTime))
                                .font(.system(size: 13, weight: .medium, design: .monospaced))
                                .foregroundColor(theme.t3)
                            Text("avg")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(theme.t4)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(theme.border, lineWidth: 1)
                    )
                }
            }
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
