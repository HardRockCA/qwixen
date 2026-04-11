import SwiftUI

struct FlipGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []

    private let puzzles: [FlipPuzzle] = PuzzleLoader.load("flip_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.flip.color }

    private var puzzle: FlipPuzzle? {
        guard !puzzles.isEmpty else { return nil }
        let idx = state.rotatingIndex(for: "flip", arrayCount: puzzles.count)
        return puzzles[idx]
    }

    private var answer: String {
        puzzle?.w.uppercased() ?? ""
    }

    private var solvedCount: Int {
        if !guesses.isEmpty { return guesses.count }
        return state.results[GameType.flip.rawValue] ?? 0
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("One word, two meanings — forward and backward.")
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // FORWARD card
            PuzzleCard {
                VStack(alignment: .leading, spacing: 5) {
                    Text("FORWARD")
                        .scaledFont(QWIXENTypography.caption())
                        .tracking(1.4)
                        .foregroundColor(accent)
                    Text(puzzle?.d1 ?? "")
                        .scaledFont(QWIXENTypography.body())
                        .foregroundColor(theme.t1)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // BACKWARD card
            PuzzleCard {
                VStack(alignment: .leading, spacing: 5) {
                    Text("BACKWARD")
                        .scaledFont(QWIXENTypography.caption())
                        .tracking(1.4)
                        .foregroundColor(accent)
                    Text(puzzle?.d2 ?? "")
                        .scaledFont(QWIXENTypography.body())
                        .foregroundColor(theme.t1)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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
                CommunityStatLine(game: .flip)
                PuzzleReportButton(game: .flip)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { setup() }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .flip, !isOver else { return }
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
                let rev = String(answer.reversed())
                Text("\(answer) backwards is \(rev)")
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

        if state.done[GameType.flip.rawValue] == true {
            isOver = true
            won = (state.results[GameType.flip.rawValue] ?? 0) > 0
            revealedHintIndices = Array(0..<answer.count)
        } else {
            state.startGameTimer(.flip)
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

        // Accept the forward word only (matching HTML: type the left-side word)
        if g == answer {
            isOver = true; won = true
            HapticManager.success()
            HapticManager.heavy()
            revealedHintIndices = Array(0..<answer.count)
            state.completeGame(.flip, guesses: guesses.count)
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
            state.loseGame(.flip)
        }
    }
}
