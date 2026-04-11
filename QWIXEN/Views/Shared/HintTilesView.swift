import SwiftUI

struct HintTilesView: View {
    let answer: String
    let revealedIndices: [Int]
    let isOver: Bool
    let won: Bool

    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { state.activeGame.color }

    var body: some View {
        if state.difficulty.showHintTiles {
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
        let isRevealed = revealedIndices.contains(idx)
        let showFull = isOver

        return ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(tileBg(revealed: isRevealed, showFull: showFull))
            RoundedRectangle(cornerRadius: 9)
                .stroke(tileBorder(revealed: isRevealed, showFull: showFull), lineWidth: 1.5)

            if showFull {
                Text(String(chars[idx]))
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(won ? accent : GameColors.red)
            } else if isRevealed {
                Text(String(chars[idx]))
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(accent)
            } else {
                Text("\u{00B7}")
                    .scaledFont(QWIXENTypography.hintTile())
                    .foregroundColor(theme.t4)
            }
        }
        .frame(minWidth: 20, maxWidth: 42, minHeight: 38, maxHeight: 42)
    }

    private func tileBg(revealed: Bool, showFull: Bool) -> Color {
        if showFull && won { return accent.opacity(0.12) }
        if showFull && !won { return GameColors.red.opacity(0.08) }
        return theme.surface2
    }

    private func tileBorder(revealed: Bool, showFull: Bool) -> Color {
        if showFull && won { return accent.opacity(0.4) }
        if showFull && !won { return GameColors.red.opacity(0.3) }
        if revealed { return accent.opacity(0.5) }
        return theme.border2
    }
}
