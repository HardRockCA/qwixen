import SwiftUI

struct GuessHistoryView: View {
    let guesses: [String]
    let answer: String

    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        let wrongGuesses = guesses.filter { $0.uppercased() != answer.uppercased() }
        if !wrongGuesses.isEmpty {
            FlowLayout(spacing: 5) {
                ForEach(Array(wrongGuesses.enumerated()), id: \.offset) { _, guess in
                    guessPill(guess)
                }
            }
            .padding(.vertical, 4)
        }
    }

    private func guessPill(_ guess: String) -> some View {
        let isCorrect = guess.uppercased() == answer.uppercased()
        let bg = isCorrect ? GameColors.green.opacity(0.14) : GameColors.red.opacity(0.12)
        let border = isCorrect ? GameColors.green.opacity(0.35) : GameColors.red.opacity(0.30)
        let textColor = isCorrect ? GameColors.green : GameColors.red

        return Text(guess.uppercased())
            .scaledFont(QWIXENTypography.guess())
            .tracking(0.7)
            .foregroundColor(textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(bg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(border, lineWidth: 1)
            )
            .accessibilityLabel("\(guess.uppercased()), \(isCorrect ? "correct" : "incorrect")")
    }
}

// MARK: - Simple Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 5

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, offset) in result.offsets.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + offset.x, y: bounds.minY + offset.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (offsets: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var offsets: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            offsets.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            totalWidth = max(totalWidth, x)
        }

        return (offsets, CGSize(width: totalWidth, height: y + rowHeight))
    }
}
