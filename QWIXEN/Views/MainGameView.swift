import SwiftUI

struct MainGameView: View {
    @EnvironmentObject var state: GameState
    @State private var keyboardVisible = false

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView()

            // Game content (scrollable, takes remaining space)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 16) {
                        // First-time intro card
                        if !state.hasSeenIntro(for: state.activeGame) {
                            GameIntroCard(game: state.activeGame) {
                                withAnimation { state.markIntroSeen(for: state.activeGame) }
                            }
                        }

                        // Game view
                        Group {
                            switch state.activeGame {
                            case .clue:  ClueGameView()
                            case .bond:  BondGameView()
                            case .grid:  GridGameView()
                            case .flip:  FlipGameView()
                            case .prism: PrismGameView()
                            case .link:  LinkGameView()
                            case .ghost: GhostGameView()
                            case .faux:  FauxGameView()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 32)
                    .padding(.bottom, 80)
                    .id("\(state.activeGame.rawValue)_\(state.dayIndex)_\(state.viewResetCounter)")
                }
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .onChange(of: state.activeGame) { _ in
                    proxy.scrollTo(state.activeGame, anchor: .top)
                }
            }

            // Input bar (above tab bar, moves with keyboard)
            InputBar()
                .background(theme.bg)

            // Tab bar (hidden when keyboard is up)
            if !keyboardVisible {
                GameTabBar()
            }
        }
        .background(theme.bg.ignoresSafeArea())
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardVisible = false
        }
        .overlay { ToastView() }
        .overlay { allDoneOverlay }
        .sheet(isPresented: $state.showSettings) {
            SettingsView().environmentObject(state)
        }
        .sheet(isPresented: $state.showStats) {
            StatsView().environmentObject(state)
        }
        .sheet(isPresented: $state.showHelp) {
            HelpView().environmentObject(state)
        }
        .sheet(isPresented: $state.showPlusUpsell) {
            QWIXENPlusUpsellView().environmentObject(state)
        }
        .sheet(isPresented: $state.showGridUpsell) {
            QWIXENPlusUpsellView().environmentObject(state)
        }
        .sheet(isPresented: $state.showPuzzleReport) {
            PuzzleReportView().environmentObject(state)
        }
        .alert("Streak Lost!", isPresented: $state.showStreakInsurancePrompt) {
            Button("Restore My Streak") {
                state.applyStreakInsurance()
            }
            Button("Maybe Later", role: .cancel) { }
        } message: {
            Text("You missed a day and lost your \(state.previousStreak)-day streak. Use streak insurance to restore it? (1 free save per week)")
        }
    }

    // MARK: - All Done Overlay
    @ViewBuilder
    private var allDoneOverlay: some View {
        if state.showAllDone {
            ZStack {
                // Dim background
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture { state.showAllDone = false }

                VStack(spacing: 16) {
                    Text("All puzzles complete!")
                        .font(.system(size: 20, weight: .heavy))
                        .tracking(1)
                        .foregroundColor(theme.t1)

                    // Game result pills
                    VStack(spacing: 8) {
                        ForEach(state.todaysGames) { game in
                            let guesses = state.results[game.rawValue] ?? 0
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(game.color)
                                    .frame(width: 10, height: 10)

                                Text(game.label)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(theme.t2)
                                    .frame(width: 60, alignment: .leading)

                                Text(guesses > 0 ? "\(guesses)" : "X")
                                    .font(.system(size: 14, weight: .heavy, design: .monospaced))
                                    .foregroundColor(guesses > 0 ? GameColors.green : GameColors.red)
                            }
                        }
                    }

                    Text("Come back tomorrow for new puzzles.")
                        .font(.system(size: 13))
                        .foregroundColor(theme.t4)
                        .multilineTextAlignment(.center)

                    // Buttons
                    VStack(spacing: 8) {
                        Button(action: shareAllResults) {
                            Text("SHARE ALL RESULTS")
                                .font(.system(size: 14, weight: .heavy))
                                .tracking(0.8)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(GameColors.accent)
                                )
                        }

                        Button(action: { state.showAllDone = false }) {
                            Text("CLOSE")
                                .font(.system(size: 13, weight: .heavy))
                                .tracking(0.8)
                                .foregroundColor(theme.t3)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                        }
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(theme.surface)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(theme.border, lineWidth: 1)
                )
                .padding(.horizontal, 32)
            }
            .transition(.opacity)
        }
    }

    private func shareAllResults() {
        let text = state.shareText()
        let av = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            if let popover = av.popoverPresentationController {
                popover.sourceView = root.view
                popover.sourceRect = CGRect(x: root.view.bounds.midX, y: root.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            root.present(av, animated: true)
        }
    }
}
