import SwiftUI

struct GhostGameView: View {
    @EnvironmentObject var state: GameState

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var visibleClueCount = 1
    @State private var revealedLetters: [Int] = []

    private let puzzles: [GhostPuzzle] = PuzzleLoader.load("ghost_puzzles")
    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private let accent = GameType.ghost.color
    private let maxGuesses = 5

    private var puzzle: GhostPuzzle? {
        guard !puzzles.isEmpty else { return nil }
        return puzzles[state.dayIndex % puzzles.count]
    }

    private var answer: String { puzzle?.answer.uppercased() ?? "" }
    private var clues: [String] { puzzle?.clues ?? [] }

    var body: some View {
        VStack(spacing: 16) {
            // Game title
            Text("A word is hiding. These clues describe its structure.")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            // Visible clues
            ForEach(0..<min(visibleClueCount, clues.count), id: \.self) { i in
                clueCard(index: i, text: clues[i])
            }

            // Letter boxes
            if !answer.isEmpty {
                HStack(spacing: 5) {
                    ForEach(0..<answer.count, id: \.self) { idx in
                        letterTile(at: idx)
                    }
                }
                .padding(.vertical, 8)
            }

            // Guess pips
            HStack(spacing: 6) {
                ForEach(0..<maxGuesses, id: \.self) { i in
                    Circle()
                        .fill(i < guesses.count
                              ? (i == guesses.count - 1 && won ? Color.green : Color.red)
                              : Color.white.opacity(0.15))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.vertical, 4)

            // Wrong guesses
            if !isOver {
                let wrongGuesses = guesses.filter { $0 != answer }
                if !wrongGuesses.isEmpty {
                    FlowLayout(spacing: 5) {
                        ForEach(Array(wrongGuesses.enumerated()), id: \.offset) { _, guess in
                            Text(guess)
                                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                .foregroundColor(.red.opacity(0.8))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(RoundedRectangle(cornerRadius: 8).fill(.red.opacity(0.1)))
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(.red.opacity(0.25), lineWidth: 1))
                        }
                    }
                }
            }

            // Result
            if isOver {
                if won {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark")
                        Text("Solved in \(guesses.count == 1 ? "1 try" : "\(guesses.count) tries")")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.green)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 10).fill(.green.opacity(0.12)))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(.green.opacity(0.3), lineWidth: 1.5))
                } else {
                    Text("The answer was \(answer)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.red)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 10).fill(.red.opacity(0.1)))
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .qwixenSubmitGuess)) { notif in
            guard state.activeGame == .ghost, !isOver else { return }
            if let input = notif.userInfo?["input"] as? String {
                submitGuess(input)
            }
        }
    }

    private func clueCard(index: Int, text: String) -> some View {
        HStack(alignment: .center, spacing: 10) {
            Text("\(index + 1)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(RoundedRectangle(cornerRadius: 8).fill(accent))

            Text(text)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white.opacity(0.9))
                .multilineTextAlignment(.leading)

            Spacer()
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.06)))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1), lineWidth: 1))
    }

    private func letterTile(at idx: Int) -> some View {
        let chars = Array(answer)
        let isRevealed = revealedLetters.contains(idx)
        let typedChars = Array(state.currentInput.uppercased())

        // Map typed chars to empty slots
        var emptySlotIdx = 0
        var typedChar: Character? = nil
        if !isOver && !isRevealed {
            for i in 0..<idx {
                if !revealedLetters.contains(i) { emptySlotIdx += 1 }
            }
            if emptySlotIdx < typedChars.count { typedChar = typedChars[emptySlotIdx] }
        }

        return ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(isOver && won ? Color.green.opacity(0.14) :
                      isOver && !won ? Color.red.opacity(0.08) :
                      typedChar != nil ? Color.white.opacity(0.08) :
                      Color.white.opacity(0.04))
            RoundedRectangle(cornerRadius: 9)
                .stroke(isOver && won ? Color.green.opacity(0.4) :
                        isOver && !won ? Color.red.opacity(0.3) :
                        isRevealed ? accent.opacity(0.5) :
                        typedChar != nil ? accent.opacity(0.3) :
                        Color.white.opacity(0.15), lineWidth: 1.5)

            if isOver {
                Text(String(chars[idx]))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(won ? .green : .red)
            } else if let tc = typedChar {
                Text(String(tc))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            } else {
                Text("\u{00B7}")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.gray)
            }
        }
        .frame(minWidth: 20, maxWidth: 42, minHeight: 38, maxHeight: 42)
    }

    private func submitGuess(_ input: String) {
        // Merge with revealed letters
        let typed = Array(input.uppercased())
        let answerChars = Array(answer)
        var result = answerChars.map { _ in Character("?") }
        var typedIdx = 0
        for i in 0..<answerChars.count {
            if revealedLetters.contains(i) {
                result[i] = answerChars[i]
            } else if typedIdx < typed.count {
                result[i] = typed[typedIdx]
                typedIdx += 1
            }
        }
        let g = String(result)

        guard !g.contains("?") else {
            state.showToast("Fill all letters"); return
        }
        if guesses.contains(g) {
            state.showToast("Already tried"); return
        }

        guesses.append(g)

        if g == answer {
            isOver = true
            won = true
            revealedLetters = Array(0..<answer.count)
            return
        }

        // Reveal a new clue on each wrong guess
        if visibleClueCount < clues.count {
            withAnimation { visibleClueCount += 1 }
        }
        // No letter reveals — sentence clues are enough

        if guesses.count >= maxGuesses {
            isOver = true
            won = false
            revealedLetters = Array(0..<answer.count)
        }
    }
}
