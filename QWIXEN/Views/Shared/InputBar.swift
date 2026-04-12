import SwiftUI

struct InputBar: View {
    @EnvironmentObject var state: GameState
    @FocusState private var isFocused: Bool

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var accent: Color { state.activeGame.color }
    private var isDone: Bool { state.done[state.activeGame.rawValue] == true }
    private var isGrid: Bool { state.activeGame == .grid }

    var body: some View {
        if (isGrid || state.activeGame == .faux) && !isDone {
            // Grid and Faux use their own input; show nothing here
            EmptyView()
        } else {
            VStack(spacing: 0) {
                if isDone {
                    shareButton
                } else {
                    inputRow
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)  // More space from content above
            .padding(.bottom, 16) // More space from tabs below
            .background(theme.bg)
        }
    }

    // MARK: - Input row
    private var inputRow: some View {
        VStack(spacing: 0) {
            // Hidden text field for keyboard capture — letters show in hint tiles
            TextField("", text: $state.currentInput)
                .textFieldStyle(.plain)
                .foregroundColor(.clear)
                .tint(.clear)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                .focused($isFocused)
                .onChange(of: isFocused) { focused in
                    if focused && !state.hasSeenIntro(for: state.activeGame) {
                        withAnimation { state.markIntroSeen(for: state.activeGame) }
                    }
                }
                .onChange(of: state.currentInput) { newValue in
                    let filtered = newValue.filter { $0.isLetter }
                    if filtered != newValue { state.currentInput = filtered }
                }
                .frame(height: 1)
                .opacity(0.01)
                .onSubmit { state.submitGuess() }

            HStack(spacing: 8) {
                if !isFocused {
                    Button(action: { isFocused = true }) {
                        Text("TAP TO TYPE")
                            .scaledFont(QWIXENTypography.button())
                            .tracking(0.8)
                            .foregroundColor(theme.t4)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.surface2)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.border2, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                } else {
                    Button(action: { state.submitGuess() }) {
                        Text("GO")
                            .scaledFont(QWIXENTypography.button())
                            .tracking(0.8)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(accent)
                            )
                    }
                    .disabled(state.currentInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(state.currentInput.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
                }
            }
        }
    }

    // MARK: - Share button
    private var shareButton: some View {
        Button(action: shareResults) {
            Text("SHARE")
                .scaledFont(QWIXENTypography.button())
                .tracking(0.8)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(accent)
                )
        }
    }

    private func shareResults() {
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
