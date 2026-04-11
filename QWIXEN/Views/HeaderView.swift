import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { state.activeGame.color }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center) {
                // Left: game info
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(state.activeGame.label)
                            .scaledFont(QWIXENTypography.gameTitle())
                            .tracking(2)
                            .foregroundColor(accent)

                        if state.qwixenPlus {
                            Text("Q+")
                                .scaledFont(QWIXENTypography.smallBadge())
                                .tracking(1)
                                .foregroundColor(GameColors.accent)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 5)
                                        .fill(GameColors.accent.opacity(0.12))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 5)
                                        .stroke(GameColors.accent.opacity(0.25), lineWidth: 1)
                                )
                                .fixedSize()
                        }
                    }

                    HStack(spacing: 0) {
                        Text(state.dateString)
                            .scaledFont(QWIXENTypography.bodySecondary())
                            .foregroundColor(theme.t4)
                            .tracking(0.3)

                        if state.streak > 0 {
                            Text("  \u{00B7}  \(state.streak) day streak")
                                .scaledFont(QWIXENTypography.bodySecondary())
                                .foregroundColor(theme.t4)
                                .tracking(0.3)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                }

                Spacer()

                // Right: timer + buttons
                HStack(spacing: 8) {
                    if state.qwixenPlus && state.timerRunning {
                        Text(state.formattedTime)
                            .scaledFont(QWIXENTypography.badge())
                            .foregroundColor(theme.t3)
                            .tracking(0.4)
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(theme.surface2)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(theme.border, lineWidth: 1)
                            )
                    }

                    headerButton(icon: "questionmark.circle") {
                        state.showHelp = true
                    }
                    headerButton(icon: "chart.bar.fill") {
                        state.showStats = true
                    }
                    headerButton(icon: "gearshape") {
                        #if DEBUG
                        state.handleSettingsGearTap()
                        #endif
                        state.showSettings = true
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .background(theme.surface)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(theme.border)
                    .frame(height: 1)
            }
            
            // Archive mode navigation bar
            if state.isArchiveMode {
                archiveNavBar
            }

            #if DEBUG
            // DEBUG: Day selector (hidden until 7 taps on gear)
            if state.devMode {
                debugDaySelector
            }
            #endif
        }
    }

    // MARK: - Archive Navigation
    private var archiveNavBar: some View {
        HStack(spacing: 12) {
            Button(action: {
                let prev = state.dayIndex - 1
                guard prev >= 0 else { return }
                state.enterArchiveMode(targetDayIndex: prev)
                HapticManager.selection()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(theme.t2)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface2)
                    )
            }
            .buttonStyle(.plain)

            Spacer()

            Text("ARCHIVE \u{00B7} Day \(state.dayIndex)")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1)
                .foregroundColor(GameColors.accent)

            Spacer()

            Button(action: {
                let todayIndex = state.dayIndex - state.debugDayOffset
                let next = state.dayIndex + 1
                if next >= todayIndex {
                    state.exitArchiveMode()
                    state.showToast("Back to today")
                } else {
                    state.enterArchiveMode(targetDayIndex: next)
                }
                HapticManager.selection()
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(theme.t2)
                    .frame(width: 36, height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface2)
                    )
            }
            .buttonStyle(.plain)

            Button(action: {
                state.exitArchiveMode()
                state.showToast("Back to today")
                HapticManager.selection()
            }) {
                Text("TODAY")
                    .font(.system(size: 12, weight: .heavy))
                    .tracking(0.6)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(GameColors.accent)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(GameColors.accent.opacity(0.08))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(GameColors.accent.opacity(0.25))
                .frame(height: 1)
        }
    }
    
    // MARK: - Debug Day Selector
    private var debugDaySelector: some View {
        HStack(spacing: 12) {
            Text("DEBUG DAY:")
                .scaledFont(QWIXENTypography.caption())
                .foregroundColor(GameColors.accent)
            
            Button(action: { 
                state.debugDayOffset -= 1
                resetAllGames()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(GameColors.accent))
            }
            
            Text("Day \(state.dayIndex) (\(state.debugDayOffset >= 0 ? "+" : "")\(state.debugDayOffset))")
                .scaledFont(QWIXENTypography.badge())
                .foregroundColor(theme.t1)
                .frame(minWidth: 100)
            
            Button(action: { 
                state.debugDayOffset += 1
                resetAllGames()
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(GameColors.accent))
            }
            
            Button(action: { 
                state.debugDayOffset = 0
                resetAllGames()
            }) {
                Text("TODAY")
                    .scaledFont(QWIXENTypography.caption())
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(GameColors.accent)
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(GameColors.accent.opacity(0.1))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(GameColors.accent.opacity(0.3))
                .frame(height: 1)
        }
    }
    
    private func resetAllGames() {
        // Clear done states to reload new day's puzzles
        state.done = [:]
        state.results = [:]
        state.currentInput = ""
    }

    private func headerButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(theme.t3)
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.surface2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(theme.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabelFor(icon: icon))
    }
    
    private func accessibilityLabelFor(icon: String) -> String {
        switch icon {
        case "questionmark.circle": return "Help"
        case "chart.bar.fill": return "Statistics"
        case "gearshape": return "Settings"
        default: return ""
        }
    }
}


