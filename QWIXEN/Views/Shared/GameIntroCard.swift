import SwiftUI

struct GameIntroCard: View {
    @EnvironmentObject var state: GameState
    let game: GameType
    let onDismiss: () -> Void

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        VStack(spacing: 16) {
            // Game name with color
            HStack(spacing: 8) {
                Image(systemName: game.iconName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(game.color)
                Text(game.label)
                    .font(.system(size: 18, weight: .heavy))
                    .tracking(2)
                    .foregroundColor(game.color)
            }

            // Description
            Text(game.helpHow)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(theme.t2)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            // Example
            Text(game.helpExample)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(theme.t3)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.surface2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(theme.border, lineWidth: 1)
                )

            // Dismiss button
            Button(action: onDismiss) {
                Text("GOT IT \u{2014} LET'S PLAY")
                    .font(.system(size: 14, weight: .heavy))
                    .tracking(0.8)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(game.color)
                    )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(theme.border, lineWidth: 1)
        )
    }
}
