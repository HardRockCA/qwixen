import SwiftUI

struct PrismGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []

    private let puzzles: [PrismPuzzle] = PuzzleLoader.load("prism_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.prism.color }

    private var puzzle: PrismPuzzle? {
        guard !puzzles.isEmpty else { return nil }
        let idx = state.rotatingIndex(for: "prism", arrayCount: puzzles.count)
        return puzzles[idx]
    }

    private var answer: String {
        puzzle?.a.uppercased() ?? ""
    }

    private var clueWords: [String] {
        puzzle?.c ?? []
    }

    private var solvedCount: Int {
        if !guesses.isEmpty { return guesses.count }
        return state.results[GameType.prism.rawValue] ?? 0
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("All four words secretly relate to one hidden word. Find it.")
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // 2x2 grid
            if clueWords.count >= 4 {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(0..<4, id: \.self) { i in
                        PuzzleCard {
                            Text(clueWords[i].uppercased())
                                .scaledFont(QWIXENTypography.puzzleText())
                                .tracking(0.8)
                                .foregroundColor(theme.t1)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(.center)
                        }
                    }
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
                CommunityStatLine(game: .prism)
                PuzzleReportButton(game: .prism)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { setup() }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .prism, !isOver else { return }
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
                Text("The hidden word was \(answer)")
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

        if state.done[GameType.prism.rawValue] == true {
            isOver = true
            won = (state.results[GameType.prism.rawValue] ?? 0) > 0
            revealedHintIndices = Array(0..<answer.count)
        } else {
            state.startGameTimer(.prism)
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
            isOver = true; won = true
            HapticManager.success()
            HapticManager.heavy()
            revealedHintIndices = Array(0..<answer.count)
            state.completeGame(.prism, guesses: guesses.count)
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
            state.loseGame(.prism)
        }
    }
}
