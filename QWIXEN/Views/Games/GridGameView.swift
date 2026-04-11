import SwiftUI

struct GridGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var selected: Set<String> = []
    @State private var solvedGroups: [GridGroup] = []
    @State private var shuffledWords: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var wrongAttempts = 0
    @State private var puzzle: GridPuzzle?
    @State private var shakeWords: Set<String> = []

    private let allPuzzles: [GridPuzzle] = PuzzleLoader.load("grid_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.grid.color }

    private var gridSolvedCount: Int {
        if wrongAttempts > 0 || !isOver { return wrongAttempts + 1 }
        let stored = state.results[GameType.grid.rawValue] ?? 0
        return stored > 0 ? stored : 1
    }

    private let groupColors: [Color] = [
        Color(hex: "3B82F6"),
        Color(hex: "F59E0B"),
        Color(hex: "EC4899")
    ]

    private var remainingWords: [String] {
        shuffledWords.filter { word in
            !solvedGroups.contains(where: { $0.w.contains(word) })
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("Find 3 groups of 4.")
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // Solved groups
            ForEach(Array(solvedGroups.enumerated()), id: \.offset) { i, group in
                solvedGroupCard(group, colorIndex: i)
            }

            if !isOver && !remainingWords.isEmpty {
                // Word grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(remainingWords, id: \.self) { word in
                        wordCell(word)
                    }
                }

                // Submit button
                Button(action: submitGroup) {
                    Text(selected.count == 4 ? "Submit Group" : (selected.count > 0 ? "Select 4 words (\(selected.count)/4)" : "Select 4 words"))
                        .scaledFont(QWIXENTypography.button())
                        .tracking(0.8)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selected.count == 4 ? accent : theme.surface3)
                        )
                }
                .disabled(selected.count != 4)
                .accessibilityLabel("Submit group")
                .accessibilityHint(selected.count == 4 ? "Submit your selection of \(selected.count) words" : "Select 4 words first")
                .accessibilityAddTraits(selected.count == 4 ? .isButton : [])
            }

            // Guess pips (below puzzle content, matching other games)
            GuessPipsView(
                maxGuesses: state.difficulty.maxGuesses,
                guesses: Array(repeating: "X", count: wrongAttempts),
                answer: "NEVER_MATCH"
            )

            if isOver {
                doneBadge
                CommunityStatLine(game: .grid)
                PuzzleReportButton(game: .grid)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { loadPuzzle() }
    }

    // MARK: - Solved group card
    private func solvedGroupCard(_ group: GridGroup, colorIndex: Int) -> some View {
        let color = groupColors[colorIndex % groupColors.count]
        return VStack(spacing: 2) {
            Text(group.l.uppercased())
                .scaledFont(QWIXENTypography.caption())
                .tracking(0.8)
                .foregroundColor(color)
            Text(group.w.joined(separator: " \u{00B7} ").uppercased())
                .scaledFont(QWIXENTypography.caption())
                .tracking(0.4)
                .foregroundColor(color.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(13)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Solved group: \(group.l). Words: \(group.w.joined(separator: ", "))")
    }

    // MARK: - Word cell
    private func wordCell(_ word: String) -> some View {
        let isSelected = selected.contains(word)
        let isShaking = shakeWords.contains(word)

        return Button {
            guard !isOver else { return }
            if selected.contains(word) {
                selected.remove(word)
                HapticManager.light()
            } else if selected.count < 4 {
                selected.insert(word)
                HapticManager.selection()
            }
        } label: {
            Text(word.uppercased())
                .scaledFont(QWIXENTypography.puzzleLabel())
                .tracking(0.3)
                .foregroundColor(isSelected ? accent : theme.t1)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 54)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? accent.opacity(0.1) : theme.surface2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? accent : theme.border, lineWidth: 1)
                )
                .offset(x: isShaking && !reduceMotion ? -4 : 0)
                .animation(
                    isShaking && !reduceMotion 
                        ? .default.repeatCount(3, autoreverses: true).speed(6) 
                        : .default, 
                    value: isShaking
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(word)
        .accessibilityHint(isSelected ? "Selected. Tap to deselect." : "Tap to select for your group.")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: - Done badge
    private var doneBadge: some View {
        Group {
            if won {
                HStack(spacing: 6) {
                    Text("\u{2713}")
                    Text("Solved in \(gridSolvedCount == 1 ? "1 try" : "\(gridSolvedCount) tries")")
                }
                .scaledFont(QWIXENTypography.badge())
                .tracking(0.8)
                .foregroundColor(GameColors.green)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(GameColors.greenDim)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(GameColors.greenBorder, lineWidth: 1.5))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                let missed = puzzle?.g.filter { g in !solvedGroups.contains(where: { $0.l == g.l }) }.map { $0.l }.joined(separator: ", ") ?? ""
                Text("Groups missed: \(missed)")
                    .scaledFont(QWIXENTypography.badge())
                    .tracking(0.8)
                    .foregroundColor(GameColors.red)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(GameColors.redDim)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(GameColors.redBorder, lineWidth: 1.5))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Logic
    private func loadPuzzle() {
        guard !allPuzzles.isEmpty else { return }

        // Determine grid difficulty based on day of week
        let epochSecs = GameState.epoch.timeIntervalSince1970 + Double(state.dayIndex) * 86400
        let dayDate = Date(timeIntervalSince1970: epochSecs)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let dow = cal.component(.weekday, from: dayDate) - 1 // 0=Sun...6=Sat

        let targetDiff = state.difficulty.gridDifficulty(dayOfWeek: dow)
        let pool = allPuzzles.filter { $0.d == targetDiff }
        let effectivePool = pool.isEmpty ? allPuzzles : pool
        let pz = effectivePool[state.dayIndex % effectivePool.count]
        puzzle = pz

        // Collect and shuffle words with seeded RNG
        var allWords: [String] = []
        for group in pz.g {
            allWords.append(contentsOf: group.w)
        }
        shuffledWords = state.seededShuffle(allWords)

        // Restore done state
        if state.done[GameType.grid.rawValue] == true {
            isOver = true
            let r = state.results[GameType.grid.rawValue] ?? 0
            won = r > 0
            // Show all groups as solved
            solvedGroups = pz.g
        } else {
            state.startGameTimer(.grid)
        }
    }

    private func submitGroup() {
        guard selected.count == 4, let pz = puzzle, !isOver else { return }
        
        HapticManager.prepare()

        // Check if selection matches any unsolved group
        var matched: GridGroup?
        for group in pz.g {
            if solvedGroups.contains(where: { $0.l == group.l }) { continue }
            if selected.allSatisfy({ group.w.contains($0) }) {
                matched = group
                break
            }
        }

        if let group = matched {
            HapticManager.success()
            withAnimation {
                solvedGroups.append(group)
                selected.removeAll()
            }

            if solvedGroups.count == pz.g.count {
                isOver = true; won = true
                HapticManager.heavy()
                state.completeGame(.grid, guesses: wrongAttempts + 1)
            } else {
                state.showToast("Correct!")
            }
        } else {
            wrongAttempts += 1

            // Check one-away
            var oneAway = false
            for group in pz.g {
                if solvedGroups.contains(where: { $0.l == group.l }) { continue }
                let hits = selected.filter { group.w.contains($0) }.count
                if hits == 3 { oneAway = true; break }
            }

            // Shake animation
            let shaking = selected
            shakeWords = shaking
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                shakeWords.removeAll()
            }

            if state.difficulty.showOneAway && oneAway {
                HapticManager.warning()
                state.showToast("One away!")
            } else {
                HapticManager.error()
                state.showToast("Not a group")
            }

            selected.removeAll()

            if wrongAttempts >= state.difficulty.maxGuesses {
                isOver = true; won = false
                HapticManager.error()
                // Reveal remaining groups
                for group in pz.g {
                    if !solvedGroups.contains(where: { $0.l == group.l }) {
                        solvedGroups.append(group)
                    }
                }
                state.loseGame(.grid)
            }
        }
    }
}
