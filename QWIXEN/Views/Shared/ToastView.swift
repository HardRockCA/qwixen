import SwiftUI

struct ToastView: View {
    @EnvironmentObject var state: GameState

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        VStack {
            Spacer()

            if let message = state.toastMessage {
                Text(message)
                    .scaledFont(QWIXENTypography.badge())
                    .foregroundColor(theme.t1)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(theme.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(theme.border2, lineWidth: 1)
                    )
                    .shadow(color: theme.bg.opacity(0.6), radius: 12, y: 4)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .padding(.bottom, 130) // above tab bar
            }
        }
        .animation(.easeInOut(duration: 0.25), value: state.toastMessage)
    }
}
