import SwiftUI

struct HelpView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var game: GameType { state.activeGame }
    private var accent: Color { game.color }

    var body: some View {
        ZStack {
            theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Handle
                    HStack { Spacer()
                        RoundedRectangle(cornerRadius: 2)
                            .fill(theme.border2)
                            .frame(width: 36, height: 4)
                        Spacer()
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                    // Header row
                    HStack {
                        Text("\(game.label) \u{2014} How to Play")
                            .font(.system(size: 16, weight: .heavy))
                            .tracking(2)
                            .foregroundColor(theme.t1)

                        Spacer()

                        Button(action: { dismiss() }) {
                            Text("\u{2715}")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(theme.t3)
                                .frame(width: 44, height: 44)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(theme.surface2)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(theme.border, lineWidth: 1)
                                )
                        }
                        .accessibilityLabel("Close")
                    }
                    .padding(.bottom, 18)

                    // How It Works
                    sectionTitle("HOW IT WORKS")
                    Text(game.helpHow)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(theme.t2)
                        .lineSpacing(5)
                        .padding(.bottom, 16)

                    // Example
                    sectionTitle("EXAMPLE")
                    Text(game.helpExample)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(theme.t2)
                        .lineSpacing(5)
                        .padding(13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(theme.surface2)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(theme.border, lineWidth: 1)
                        )
                        .padding(.bottom, 16)

                    // Guesses
                    sectionTitle("GUESSES")
                    Text("You have limited guesses. Check your difficulty setting for the exact number. Fresh puzzles every day at midnight.")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(theme.t2)
                        .lineSpacing(5)
                        .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .heavy))
            .tracking(1.4)
            .foregroundColor(theme.t4)
            .padding(.bottom, 7)
    }
}
