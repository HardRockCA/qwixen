import SwiftUI

struct GuessPipsView: View {
    let maxGuesses: Int
    let guesses: [String]
    let answer: String

    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<maxGuesses, id: \.self) { idx in
                pip(at: idx)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pipsAccessibilityLabel)
    }
    
    private var pipsAccessibilityLabel: String {
        let guessCount = guesses.count
        let remaining = maxGuesses - guessCount
        
        if guessCount == 0 {
            return "\(maxGuesses) guesses remaining"
        } else {
            let correctCount = guesses.filter { $0.uppercased() == answer.uppercased() }.count
            let incorrectCount = guessCount - correctCount
            
            var parts: [String] = []
            if incorrectCount > 0 {
                parts.append("\(incorrectCount) incorrect")
            }
            if correctCount > 0 {
                parts.append("\(correctCount) correct")
            }
            parts.append("\(remaining) remaining")
            
            return parts.joined(separator: ", ")
        }
    }

    private func pip(at idx: Int) -> some View {
        let color: Color = {
            guard idx < guesses.count else { return theme.border2 }
            let g = guesses[idx].uppercased()
            return g == answer.uppercased() ? GameColors.green : GameColors.red
        }()

        return RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .frame(width: 26, height: 5)
    }
}
