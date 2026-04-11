import SwiftUI

struct ClueGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []
    @State private var visibleClueCount: Int = 1

    private let puzzles: [CluePuzzle] = PuzzleLoader.load("clue_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.clue.color }

    private var puzzle: CluePuzzle? {
        guard !puzzles.isEmpty else { return nil }
        return puzzles[state.dayIndex % puzzles.count]
    }

    private var answer: String {
        puzzle?.w.uppercased() ?? ""
    }

    private var allClues: [String] {
        puzzle?.allClues ?? []
    }

    private var solvedCount: Int {
        if !guesses.isEmpty { return guesses.count }
        return state.results[GameType.clue.rawValue] ?? 0
    }

    var body: some View {
        VStack(spacing: 14) {
            // Instruction
            Text("The clues describe the same word.")
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // Clue cards
            ForEach(0..<allClues.count, id: \.self) { i in
                if i < visibleClueCount || state.difficulty == .extreme || isOver {
                    clueCard(index: i, text: allClues[i])
                        .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .top)))
                }
            }

            // Hint tiles
            if !answer.isEmpty {
                HintTilesView(
                    answer: answer,
                    revealedIndices: revealedHintIndices,
                    isOver: isOver,
                    won: won
                )
            }

            if !isOver {
                // Guess pips
                GuessPipsView(
                    maxGuesses: state.difficulty.maxGuesses,
                    guesses: guesses,
                    answer: answer
                )

                // Guess history
                GuessHistoryView(guesses: guesses, answer: answer)
            }

            // Done badge
            if isOver {
                doneBadge
                CommunityStatLine(game: .clue)
                PuzzleReportButton(game: .clue)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { setup() }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .clue, !isOver else { return }
            if let input = notif.userInfo?["input"] as? String {
                submitGuess(input)
            }
        }
    }

    // MARK: - Clue card
    private func clueCard(index: Int, text: String) -> some View {
        PuzzleCard {
            HStack(alignment: .center, spacing: 10) {
                Text("\(index + 1)")
                    .scaledFont(QWIXENTypography.puzzleLabel())
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(accent)
                    )

                Text(text)
                    .scaledFont(QWIXENTypography.body())
                    .foregroundColor(theme.t1)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Clue \(index + 1): \(text)")
    }

    // MARK: - Done badge
    private var doneBadge: some View {
        Group {
            if won {
                HStack(spacing: 6) {
                    Text("\u{2713}")
                    Text("Solved in \(solvedCount == 1 ? "1 try" : "\(solvedCount) tries")")
                }
                .scaledFont(QWIXENTypography.badge())
                .tracking(0.8)
                .foregroundColor(GameColors.green)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(GameColors.greenDim)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(GameColors.greenBorder, lineWidth: 1.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Text("The answer was \(answer)")
                    .scaledFont(QWIXENTypography.badge())
                    .tracking(0.8)
                    .foregroundColor(GameColors.red)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(GameColors.redDim)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(GameColors.redBorder, lineWidth: 1.5)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Logic
    private func setup() {
        hintOrder = DifficultyTier.hintOrder(for: answer.count)
        visibleClueCount = state.difficulty == .extreme ? allClues.count : 1

        // Restore done state
        if state.done[GameType.clue.rawValue] == true {
            isOver = true
            won = (state.results[GameType.clue.rawValue] ?? 0) > 0
            visibleClueCount = allClues.count
            // Reveal all hint tiles
            revealedHintIndices = Array(0..<answer.count)
        } else {
            state.startGameTimer(.clue)
        }
    }

    private func mergeWithHints(_ input: String) -> String {
        let typed = Array(input.uppercased())
        let answerChars = Array(answer)
        var result = answerChars.map { _ in Character("?") }
        var typedIdx = 0
        for i in 0..<answerChars.count {
            if revealedHintIndices.contains(i) && state.difficulty.showHintTiles {
                result[i] = answerChars[i]
            } else if typedIdx < typed.count {
                result[i] = typed[typedIdx]
                typedIdx += 1
            }
        }
        return String(result)
    }

    private func submitGuess(_ input: String) {
        let g = mergeWithHints(input)
        guard !g.isEmpty, !g.contains("?") else {
            let emptySlots = answer.count - revealedHintIndices.count
            HapticManager.light()
            state.showToast("\(emptySlots) more letter\(emptySlots == 1 ? "" : "s") needed"); return
        }
        if guesses.contains(g) {
            HapticManager.light()
            state.showToast("Already tried \(g)"); return
        }

        guesses.append(g)

        if g == answer {
            isOver = true
            won = true
            HapticManager.success()
            HapticManager.heavy()
            withAnimation { visibleClueCount = allClues.count }
            revealedHintIndices = Array(0..<answer.count)
            state.completeGame(.clue, guesses: guesses.count)
            return
        }

        HapticManager.error()

        // Progressive clue reveals
        let reveals = state.difficulty.progressiveRevealGuesses()
        if let idx = reveals.firstIndex(of: guesses.count) {
            let newCount = visibleClueCount + 1
            if newCount <= allClues.count {
                withAnimation { visibleClueCount = newCount }
                let msg = idx == 0 ? "New clue revealed" : "Final clue revealed"
                HapticManager.warning()
                state.showToast(msg)
            }
        }

        // Hint letter reveals
        if state.difficulty.shouldRevealHintLetter(answerLength: answer.count, guessCount: guesses.count) {
            if !hintOrder.isEmpty {
                let nextIdx = hintOrder.removeFirst()
                withAnimation { revealedHintIndices.append(nextIdx) }
            }
        }

        if guesses.count >= state.difficulty.maxGuesses {
            isOver = true
            won = false
            HapticManager.error()
            withAnimation { visibleClueCount = allClues.count }
            revealedHintIndices = Array(0..<answer.count)
            state.loseGame(.clue)
        }
    }
}
