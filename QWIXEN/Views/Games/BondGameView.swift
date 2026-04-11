import SwiftUI

struct BondGameView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []
    @State private var visibleWordCount: Int = 3

    private let morphPuzzles: [MorphPuzzle] = PuzzleLoader.load("bond_morph")
    private let nexusPuzzles: [NexusPuzzle] = PuzzleLoader.load("bond_nexus")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { GameType.bond.color }

    // Day index determines morph vs nexus: even = morph, odd = nexus
    private var isMorph: Bool { state.dayIndex % 2 == 0 }

    private var morphPuzzle: MorphPuzzle? {
        guard !morphPuzzles.isEmpty else { return nil }
        return morphPuzzles[state.dayIndex % morphPuzzles.count]
    }

    private var nexusPuzzle: NexusPuzzle? {
        guard !nexusPuzzles.isEmpty else { return nil }
        return nexusPuzzles[state.dayIndex % nexusPuzzles.count]
    }

    private var answer: String {
        if isMorph { return morphPuzzle?.e.uppercased() ?? "" }
        return nexusPuzzle?.n.uppercased() ?? ""
    }

    private var words: [String] {
        if isMorph { return morphPuzzle?.w ?? [] }
        return nexusPuzzle?.w ?? []
    }

    private var solvedCount: Int {
        if !guesses.isEmpty { return guesses.count }
        return state.results[GameType.bond.rawValue] ?? 0
    }

    private var instruction: String {
        if isMorph {
            guard let p = morphPuzzle else { return "" }
            return p.p == "pre" ? "Add one word BEFORE each:" : "Add one word AFTER each:"
        } else {
            guard let p = nexusPuzzle else { return "" }
            switch p.t {
            case 1: return "Add one word BEFORE each:"
            case 2: return "Add one word AFTER each:"
            default: return "One word connects all five \u{2014} before some, after others:"
            }
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            Text(instruction)
                .scaledFont(QWIXENTypography.body())
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            // Word rows
            ForEach(0..<words.count, id: \.self) { i in
                if i < effectiveVisibleCount || isOver {
                    wordRow(word: words[i], index: i)
                        .transition(.opacity.combined(with: .move(edge: .top)))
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
                GuessPipsView(
                    maxGuesses: state.difficulty.maxGuesses,
                    guesses: guesses,
                    answer: answer
                )

                GuessHistoryView(guesses: guesses, answer: answer)
            }

            if isOver {
                doneBadge
                CommunityStatLine(game: .bond)
                PuzzleReportButton(game: .bond)
                    .padding(.bottom, 20)
            }
        }
        .onAppear { setup() }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .bond, !isOver else { return }
            if let input = notif.userInfo?["input"] as? String {
                submitGuess(input)
            }
        }
    }

    private var effectiveVisibleCount: Int {
        state.difficulty == .extreme ? words.count : visibleWordCount
    }

    // MARK: - Word row (3-column: slot | word | slot)
    private func wordRow(word: String, index: Int) -> some View {
        let position = slotPosition(for: word)

        return PuzzleCard {
            HStack(spacing: 0) {
                // Left column
                if position == .left {
                    slotBox
                } else {
                    Color.clear.frame(width: 28, height: 28)
                }

                // Center: word
                Text(word.uppercased())
                    .scaledFont(QWIXENTypography.puzzleText())
                    .tracking(0.8)
                    .foregroundColor(theme.t1)
                    .frame(maxWidth: .infinity)

                // Right column
                if position == .right {
                    slotBox
                } else {
                    Color.clear.frame(width: 28, height: 28)
                }
            }
        }
    }

    private var slotBox: some View {
        Group {
            if isOver {
                Text(answer)
                    .scaledFont(QWIXENTypography.puzzleLabel())
                    .foregroundColor(won ? GameColors.green : GameColors.red)
                    .frame(minWidth: 28, minHeight: 28)
                    .padding(.horizontal, 4)
            } else {
                Text("?")
                    .scaledFont(QWIXENTypography.puzzleText())
                    .foregroundColor(accent)
                    .frame(width: 28, height: 28)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(accent, style: StrokeStyle(lineWidth: 2, dash: [4]))
                    )
            }
        }
    }

    private enum SlotPos { case left, right }

    private func slotPosition(for word: String) -> SlotPos {
        if isMorph {
            guard let p = morphPuzzle else { return .left }
            // "pre" means answer goes before word, so slot is on left
            // "suf" means answer goes after word, so slot is on right
            return p.p == "pre" ? .left : .right
        } else {
            guard let p = nexusPuzzle else { return .left }
            switch p.t {
            case 1: return .left   // answer before each
            case 2: return .right  // answer after each
            default:
                // Mixed: bw = words that come BEFORE the answer (so answer is AFTER them = slot on right)
                // Actually HTML logic: bw words get empty|word|slot (slot on right)
                // Others get slot|word|empty (slot on left)
                let bw = p.bw ?? []
                let wordLower = word.lowercased()
                let inBw = bw.contains(where: { $0.lowercased() == wordLower })
                return inBw ? .right : .left
            }
        }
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

    // MARK: - Logic
    private func setup() {
        hintOrder = DifficultyTier.hintOrder(for: answer.count)
        visibleWordCount = state.difficulty == .extreme ? words.count : 3

        if state.done[GameType.bond.rawValue] == true {
            isOver = true
            won = (state.results[GameType.bond.rawValue] ?? 0) > 0
            visibleWordCount = words.count
            revealedHintIndices = Array(0..<answer.count)
        } else {
            state.startGameTimer(.bond)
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
            withAnimation { visibleWordCount = words.count }
            revealedHintIndices = Array(0..<answer.count)
            state.completeGame(.bond, guesses: guesses.count)
            return
        }

        HapticManager.error()

        // Progressive word reveals
        let reveals = state.difficulty.progressiveRevealGuesses()
        if let idx = reveals.firstIndex(of: guesses.count) {
            let newCount = visibleWordCount + 1
            if newCount <= words.count {
                withAnimation { visibleWordCount = newCount }
                let msg = idx == 0 ? "New word revealed" : "Final word revealed"
                HapticManager.warning()
                state.showToast(msg)
            }
        }

        // Hint letters
        if state.difficulty.shouldRevealHintLetter(answerLength: answer.count, guessCount: guesses.count) {
            if !hintOrder.isEmpty {
                let nextIdx = hintOrder.removeFirst()
                withAnimation { revealedHintIndices.append(nextIdx) }
            }
        }

        if guesses.count >= state.difficulty.maxGuesses {
            isOver = true; won = false
            HapticManager.error()
            withAnimation { visibleWordCount = words.count }
            revealedHintIndices = Array(0..<answer.count)
            state.loseGame(.bond)
        }
    }
}
