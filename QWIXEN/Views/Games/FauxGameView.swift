import SwiftUI

struct FauxGameView: View {
    @EnvironmentObject var state: GameState

    @State private var isOver = false
    @State private var won = false
    @State private var selectedWordIndex: Int? = nil
    @State private var correctionInput = ""
    @State private var showCorrectionInput = false
    @FocusState private var correctionFocused: Bool

    private let puzzles: [FauxPuzzle] = PuzzleLoader.load("faux_puzzles")
    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private let accent = GameType.faux.color

    private var puzzle: FauxPuzzle? {
        guard !puzzles.isEmpty else { return nil }
        return puzzles[state.dayIndex % puzzles.count]
    }

    private var sentenceWords: [String] {
        puzzle?.sentence.components(separatedBy: " ") ?? []
    }

    var body: some View {
        VStack(spacing: 16) {
            // Instructions
            if !showCorrectionInput {
                Text("Tap the word that sounds wrong.\nOr tap NO ERROR if the sentence is correct.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }

            // Sentence with tappable words
            FlowLayout(spacing: 6) {
                ForEach(Array(sentenceWords.enumerated()), id: \.offset) { index, word in
                    wordButton(word: word, index: index)
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.04)))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.1), lineWidth: 1))

            // Step 2: Type the correction
            if showCorrectionInput && !isOver {
                VStack(spacing: 10) {
                    Text("Now type the correct spelling:")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(accent)

                    HStack(spacing: 8) {
                        TextField("Correct word...", text: $correctionInput)
                            .textFieldStyle(.plain)
                            .font(.system(size: 18, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.asciiCapable)
                            .focused($correctionFocused)
                            .frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.06)))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(accent.opacity(0.4), lineWidth: 1.5))
                            .onSubmit { submitCorrection() }

                        Button(action: { submitCorrection() }) {
                            Text("GO")
                                .font(.system(size: 16, weight: .heavy))
                                .foregroundColor(.white)
                                .frame(width: 60, height: 50)
                                .background(RoundedRectangle(cornerRadius: 12).fill(accent))
                        }
                        .disabled(correctionInput.trimmingCharacters(in: .whitespaces).isEmpty)
                        .opacity(correctionInput.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
                    }
                }
            }

            // No Error button (only before selecting a word)
            if !isOver && !showCorrectionInput {
                Button(action: { tapNoError() }) {
                    Text("NO ERROR")
                        .font(.system(size: 14, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.1)))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.2), lineWidth: 1.5))
                }
            }

            // Result
            if isOver {
                resultView
            }
        }
    }

    private func wordButton(word: String, index: Int) -> some View {
        let cleanWord = word.trimmingCharacters(in: .punctuationCharacters)
        let isWrongWord = puzzle?.hasError == true && cleanWord.lowercased() == puzzle?.wrongWord.lowercased()
        let isSelected = selectedWordIndex == index

        return Button(action: {
            guard !isOver && !showCorrectionInput else { return }
            selectWord(index: index)
        }) {
            Text(word)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(
                    isOver && isWrongWord ? .red :
                    isOver && isSelected && !isWrongWord ? .orange :
                    isSelected ? accent :
                    .white.opacity(0.9)
                )
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(isOver && isWrongWord ? Color.red.opacity(0.12) :
                              isSelected ? accent.opacity(0.12) :
                              Color.clear)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isOver && isWrongWord ? Color.red.opacity(0.4) :
                                isSelected ? accent.opacity(0.4) :
                                Color.clear, lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
        .disabled(isOver || showCorrectionInput)
    }

    private func selectWord(index: Int) {
        selectedWordIndex = index
        showCorrectionInput = true
        correctionInput = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            correctionFocused = true
        }
    }

    private func submitCorrection() {
        guard let puzzle = puzzle, let selected = selectedWordIndex else { return }
        let correction = correctionInput.trimmingCharacters(in: .whitespaces).lowercased()
        guard !correction.isEmpty else { return }

        let cleanSelected = sentenceWords[selected].trimmingCharacters(in: .punctuationCharacters).lowercased()

        isOver = true
        correctionFocused = false

        if puzzle.hasError &&
           cleanSelected == puzzle.wrongWord.lowercased() &&
           correction == puzzle.correctWord.lowercased() {
            won = true
        } else {
            won = false
        }
    }

    private func tapNoError() {
        guard let puzzle = puzzle else { return }
        isOver = true
        won = !puzzle.hasError
    }

    @ViewBuilder
    private var resultView: some View {
        VStack(spacing: 8) {
            if won {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                    if puzzle?.hasError == true {
                        Text("\"\(puzzle?.wrongWord ?? "")\" \u{2192} \"\(puzzle?.correctWord ?? "")\"")
                    } else {
                        Text("No error — sharp eyes!")
                    }
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.green)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 10).fill(.green.opacity(0.12)))
            } else {
                VStack(spacing: 4) {
                    if let puzzle = puzzle {
                        if puzzle.hasError {
                            Text("\"\(puzzle.wrongWord)\" should be \"\(puzzle.correctWord)\"")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.red)
                        } else {
                            Text("The sentence was actually correct!")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 10).fill(.red.opacity(0.1)))
            }
        }
    }
}
