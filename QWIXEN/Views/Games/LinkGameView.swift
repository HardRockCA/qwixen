import SwiftUI

struct LinkGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []

    private let puzzles: [LinkPuzzle] = PuzzleLoader.load("link_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.link.color }

    private var puzzle: LinkPuzzle? {
        guard !puzzles.isEmpty else { return nil }
        return puzzles[state.dayIndex % puzzles.count]
    }

    private var answer: String {
        puzzle?.ans.uppercased() ?? ""
    }

    private var altAnswers: [String] {
        (puzzle?.alt ?? []).map { $0.uppercased() }
    }

    private var solvedCount: Int {
        if !guesses.isEmpty { return guesses.count }
        return state.results[GameType.link.rawValue] ?? 0
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("Find the word that bridges both sides.")
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // Formula: LEFT  ?  RIGHT
            HStack(spacing: 8) {
                // Left word
                PuzzleCard {
                    Text(puzzle?.a.uppercased() ?? "")
                        .scaledFont(QWIXENTypography.puzzleText())
                        .tracking(0.8)
                        .foregroundColor(theme.t1)
                        .frame(maxWidth: .infinity)
                }

                // Slot
                Text("?")
                    .scaledFont(QWIXENTypography.puzzleText())
                    .foregroundColor(accent)
                    .frame(minWidth: 54, minHeight: 54)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(accent, style: StrokeStyle(lineWidth: 2, dash: [5]))
                    )

                // Right word
                PuzzleCard {
                    Text(puzzle?.b.uppercased() ?? "")
                        .scaledFont(QWIXENTypography.puzzleText())
                        .tracking(0.8)
                        .foregroundColor(theme.t1)
                        .frame(maxWidth: .infinity)
                }
            }

            if !answer.isEmpty {
                HintTilesView(
                    answer: answer,
                    revealedIndices: revealedHintIndices,
                    isOver: isOver,
                    won: won
                )
            }

            if !isOver {
                GuessPipsView(
                    maxGuesses: state.difficulty.maxGuesses,
                    guesses: guesses,
                    answer: answer
                )

                GuessHistoryView(guesses: guesses, answer: answer)
            }

            if isOver {
                doneBadge
                CommunityStatLine(game: .link)
                PuzzleReportButton(game: .link)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { setup() }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .link, !isOver else { return }
            if let input = notif.userInfo?["input"] as? String {
                submitGuess(input)
            }
        }
    }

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
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(GameColors.greenBorder, lineWidth: 1.5))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Text("The answer was \(answer)")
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

    private func setup() {
        hintOrder = DifficultyTier.hintOrder(for: answer.count)

        if state.done[GameType.link.rawValue] == true {
            isOver = true
            won = (state.results[GameType.link.rawValue] ?? 0) > 0
            revealedHintIndices = Array(0..<answer.count)
        } else {
            state.startGameTimer(.link)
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
        // Check if raw input matches an alternate answer (may have different length)
        let rawInput = input.uppercased().trimmingCharacters(in: .whitespaces)
        let g: String
        if altAnswers.contains(rawInput) && rawInput.count != answer.count {
            g = rawInput
        } else {
            g = mergeWithHints(input)
            guard !g.isEmpty, !g.contains("?") else {
                let emptySlots = answer.count - revealedHintIndices.count
                HapticManager.light()
                state.showToast("\(emptySlots) more letter\(emptySlots == 1 ? "" : "s") needed"); return
            }
        }
        if guesses.contains(g) {
            HapticManager.light()
            state.showToast("Already tried \(g)"); return
        }

        guesses.append(g)

        let isCorrect = g == answer || altAnswers.contains(g)

        if isCorrect {
            isOver = true; won = true
            HapticManager.success()
            HapticManager.heavy()
            revealedHintIndices = Array(0..<answer.count)
            state.completeGame(.link, guesses: guesses.count)
            return
        }

        HapticManager.error()

        if state.difficulty.shouldRevealHintLetter(answerLength: answer.count, guessCount: guesses.count) {
            if !hintOrder.isEmpty {
                let nextIdx = hintOrder.removeFirst()
                withAnimation { revealedHintIndices.append(nextIdx) }
            }
        }

        if guesses.count >= state.difficulty.maxGuesses {
            isOver = true; won = false
            HapticManager.error()
            revealedHintIndices = Array(0..<answer.count)
            state.loseGame(.link)
        }
    }
}
