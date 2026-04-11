import SwiftUI

struct HintTilesView: View {
    let answer: String
    let revealedIndices: [Int]
    let isOver: Bool
    let won: Bool

    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { state.activeGame.color }
    private var typedChars: [Character] { Array(state.currentInput.uppercased()) }

    /// Maps typed characters into the empty (non-revealed) tile positions
    private func typedCharForSlot(_ idx: Int) -> Character? {
        guard !isOver else { return nil }
        let isRevealed = revealedIndices.contains(idx) && state.difficulty.showHintTiles
        guard !isRevealed else { return nil }
        // Count how many empty slots come before this index
        var emptySlotIndex = 0
        for i in 0..<idx {
            let revealed = revealedIndices.contains(i) && state.difficulty.showHintTiles
            if !revealed { emptySlotIndex += 1 }
        }
        guard emptySlotIndex < typedChars.count else { return nil }
        return typedChars[emptySlotIndex]
    }

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<answer.count, id: \.self) { idx in
                tile(at: idx)
            }
        }
        .padding(.vertical, 4)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(hintAccessibilityLabel)
    }
    
    private var hintAccessibilityLabel: String {
        let chars = Array(answer)
        var result = "Answer hint: "
        
        if isOver {
            result += answer.map { String($0) }.joined(separator: " ")
        } else {
            for idx in 0..<answer.count {
                if revealedIndices.contains(idx) {
                    result += "\(chars[idx]) "
                } else {
                    result += "blank "
                }
            }
        }
        
        return result
    }

    private func tile(at idx: Int) -> some View {
        let chars = Array(answer)
        let isRevealed = revealedIndices.contains(idx) && state.difficulty.showHintTiles
        let showFull = isOver
        let typedChar = typedCharForSlot(idx)

        return ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(tileBg(revealed: isRevealed, showFull: showFull, hasTyped: typedChar != nil))
            RoundedRectangle(cornerRadius: 9)
                .stroke(tileBorder(revealed: isRevealed, showFull: showFull, hasTyped: typedChar != nil), lineWidth: 1.5)

            if showFull {
                Text(String(chars[idx]))
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(won ? GameColors.green : GameColors.red)
            } else if isRevealed {
                Text(String(chars[idx]))
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(accent)
            } else if let tc = typedChar {
                Text(String(tc))
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(theme.t1)
            } else {
                Text("\u{00B7}")
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(theme.t4)
            }
        }
        .frame(minWidth: 20, maxWidth: 42, minHeight: 38, maxHeight: 42)
    }

    private func tileBg(revealed: Bool, showFull: Bool, hasTyped: Bool = false) -> Color {
        if showFull && won { return GameColors.green.opacity(0.14) }
        if showFull && !won { return GameColors.red.opacity(0.08) }
        if hasTyped { return theme.surface3 }
        return theme.surface2
    }

    private func tileBorder(revealed: Bool, showFull: Bool, hasTyped: Bool = false) -> Color {
        if showFull && won { return GameColors.green.opacity(0.4) }
        if showFull && !won { return GameColors.red.opacity(0.3) }
        if revealed { return accent.opacity(0.5) }
        if hasTyped { return accent.opacity(0.3) }
        return theme.border2
    }
}
