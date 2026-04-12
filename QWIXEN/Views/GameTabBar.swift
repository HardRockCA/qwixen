import SwiftUI

struct GameTabBar: View {
    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(theme.border)
                .frame(height: 1)

            HStack(spacing: 0) {
                ForEach(state.todaysGames) { game in
                    tabItem(game)
                }
            }
            .padding(.top, 6)
            .padding(.bottom, 8)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
        .background(
            theme.surface
                .ignoresSafeArea(.container, edges: .bottom)
        )
    }

    private func tabItem(_ game: GameType) -> some View {
        let isActive = state.activeGame == game
        let isDone = state.done[game.rawValue] == true
        let isLocked = [GameType.grid, .link, .flip, .prism].contains(game) && !state.qwixenPlus
        let tabColor = isLocked ? theme.t4 : (isActive ? game.color : theme.t4)

        return Button(action: {
            HapticManager.selection()
            if isLocked {
                state.showPlusUpsell = true
            } else {
                state.currentInput = ""
                state.activeGame = game
            }
        }) {
            VStack(spacing: 3) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: isLocked ? "lock.fill" : game.iconName)
                        .font(.system(size: isLocked ? 18 : 20))
                        .foregroundColor(tabColor)

                    if isDone && !isLocked {
                        Circle()
                            .fill(GameColors.green)
                            .frame(width: 6, height: 6)
                            .offset(x: 4, y: -2)
                    }
                }

                Text(game.label)
                    .scaledFont(QWIXENTypography.tabLabel())
                    .tracking(0.6)
                    .foregroundColor(tabColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .opacity(isLocked ? 0.6 : 1.0)
            .overlay(alignment: .bottom) {
                if isActive && !isLocked {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(game.color)
                        .frame(height: 2)
                        .padding(.horizontal, 20)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isLocked ? "\(game.label), locked" : game.label)
        .accessibilityHint(isLocked ? "Requires QWIXEN Plus. \(game.pillDescription)" : (isDone ? "Completed. \(game.pillDescription)" : game.pillDescription))
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
    }
}
