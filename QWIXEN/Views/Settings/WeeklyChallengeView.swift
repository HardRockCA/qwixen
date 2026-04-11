import SwiftUI
import Combine

struct WeeklyChallengeView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    @State private var guesses: [String] = []
    @State private var isOver = false
    @State private var won = false
    @State private var revealedHintIndices: [Int] = []
    @State private var hintOrder: [Int] = []
    @State private var timerSeconds: Int = 0
    @State private var timerRunning = false
    @State private var timerCancellable: AnyCancellable?
    @State private var startTime: Date?
    @State private var currentInput: String = ""
    @FocusState private var isFocused: Bool

    private let linkPuzzles: [LinkPuzzle] = PuzzleLoader.load("link_puzzles")

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { Color(hex: "DC2626") } // LINK red

    // Pick a harder puzzle (6+ letter answer) for the weekly challenge
    private var puzzle: LinkPuzzle? {
        let hard = linkPuzzles.filter { $0.ans.count >= 6 }
        guard !hard.isEmpty else { return linkPuzzles.first }
        return hard[state.weekIndex % hard.count]
    }

    private var answer: String { puzzle?.ans.uppercased() ?? "" }
    private var weekKey: String { "w\(state.weekIndex)" }

    private var existingResult: WeeklyChallengeResult? {
        state.weeklyStats.results[weekKey]
    }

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
                    Text("WEEKLY CHALLENGE")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    Text("QWIXEN+")
                        .font(.system(size: 12, weight: .bold))
                        .tracking(1)
                        .foregroundColor(GameColors.accent)
                        .padding(.bottom, 20)

                    sundayChallenge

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
                    .padding(.top, 24)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
        .onAppear { setup() }
        .onDisappear { timerCancellable?.cancel() }
    }

    // MARK: - Not Sunday
    private var notSundayView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar")
                .font(.system(size: 40))
                .foregroundColor(theme.t4)

            Text("Weekly Challenge available every Sunday")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)

            Text("Next challenge in \(state.nextSundayDays) day\(state.nextSundayDays == 1 ? "" : "s")")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(GameColors.accent)

            // Show best time if exists
            if state.weeklyStats.bestTime > 0 {
                VStack(spacing: 4) {
                    Text("PERSONAL BEST")
                        .font(.system(size: 12, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(theme.t4)
                    Text(formatTime(state.weeklyStats.bestTime))
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(GameColors.green)
                }
                .padding(.top, 8)
            }
        }
        .padding(.vertical, 40)
    }

    // MARK: - Sunday Challenge
    private var sundayChallenge: some View {
        VStack(spacing: 16) {
            // Already completed
            if let result = existingResult {
                completedView(result)
            } else {
                activeChallengeView
            }
        }
    }

    private func completedView(_ result: WeeklyChallengeResult) -> some View {
        VStack(spacing: 16) {
            if result.won {
                Text("Solved in \(formatTime(result.time))")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(GameColors.green)
            } else {
                Text("The answer was \(answer)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(GameColors.red)
            }

            if state.weeklyStats.bestTime > 0 {
                VStack(spacing: 4) {
                    Text("PERSONAL BEST")
                        .font(.system(size: 12, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(theme.t4)
                    Text(formatTime(state.weeklyStats.bestTime))
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(GameColors.accent)
                }
            }
        }
        .padding(.vertical, 20)
    }

    private var activeChallengeView: some View {
        VStack(spacing: 16) {
            // Timer
            Text(formatTime(timerSeconds))
                .font(.system(size: 32, weight: .bold, design: .monospaced))
                .foregroundColor(theme.t1)

            if state.weeklyStats.bestTime > 0 {
                Text("Best: \(formatTime(state.weeklyStats.bestTime))")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(theme.t4)
            }

            // Link puzzle display
            if let p = puzzle {
                HStack(spacing: 8) {
                    Text(p.a.uppercased())
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.t1)

                    Text("+")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.t4)

                    Text("?")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(accent)

                    Text("+")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(theme.t4)

                    Text(p.b.uppercased())
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(theme.t1)
                }
                .padding(.vertical, 8)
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

            // Guess pips
            GuessPipsView(maxGuesses: 5, guesses: guesses, answer: answer)

            // Guess history
            GuessHistoryView(guesses: guesses, answer: answer)

            // Done badge
            if isOver {
                if won {
                    Text("Solved in \(formatTime(timerSeconds))")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(GameColors.green)
                } else {
                    Text("The answer was \(answer)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(GameColors.red)
                }
            }

            // Input
            if !isOver {
                HStack(spacing: 8) {
                    TextField("", text: $currentInput)
                        .textFieldStyle(.plain)
                        .font(.system(size: 18, weight: .semibold, design: .monospaced))
                        .foregroundColor(theme.t1)
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($isFocused)
                        .onChange(of: currentInput) { newValue in
                            let filtered = newValue.filter { $0.isLetter }
                            if filtered != newValue { currentInput = filtered }
                        }
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(theme.surface2)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(isFocused ? accent : theme.border2, lineWidth: 1.5)
                        )
                        .onSubmit { submitGuess() }

                    Button(action: { submitGuess() }) {
                        Text("GO")
                            .font(.system(size: 16, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 50)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(accent)
                            )
                    }
                    .disabled(currentInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(currentInput.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
                }
            }
        }
    }

    // MARK: - Logic
    private func setup() {
        guard state.isSunday, existingResult == nil else { return }
        hintOrder = DifficultyTier.hintOrder(for: answer.count)
        startTime = Date()
        timerRunning = true
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                if let start = startTime {
                    timerSeconds = Int(Date().timeIntervalSince(start))
                }
            }
    }

    private func submitGuess() {
        let g = currentInput.uppercased().trimmingCharacters(in: .whitespaces)
        guard !g.isEmpty, !isOver else { return }
        currentInput = ""

        if g.count < 2 {
            state.showToast("Too short"); return
        }
        if guesses.contains(g) {
            state.showToast("Already tried \(g)"); return
        }

        guesses.append(g)

        // Check alternates too
        let alts = puzzle?.alt?.map { $0.uppercased() } ?? []
        if g == answer || alts.contains(g) {
            isOver = true
            won = true
            timerCancellable?.cancel()
            HapticManager.success()
            revealedHintIndices = Array(0..<answer.count)
            recordResult(won: true)
            return
        }

        HapticManager.error()

        // Hint reveals at guesses 2 and 4
        if guesses.count == 2 || guesses.count == 4 {
            if !hintOrder.isEmpty {
                let nextIdx = hintOrder.removeFirst()
                withAnimation { revealedHintIndices.append(nextIdx) }
            }
        }

        if guesses.count >= 5 {
            isOver = true
            won = false
            timerCancellable?.cancel()
            HapticManager.error()
            revealedHintIndices = Array(0..<answer.count)
            recordResult(won: false)
        }
    }

    private func recordResult(won: Bool) {
        var result = WeeklyChallengeResult()
        result.won = won
        result.time = timerSeconds
        result.guesses = guesses.count
        state.weeklyStats.results[weekKey] = result

        if won {
            let existing = state.weeklyStats.bestTime
            if existing == 0 || timerSeconds < existing {
                state.weeklyStats.bestTime = timerSeconds
            }
        }

        state.save()
    }

    private func formatTime(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
