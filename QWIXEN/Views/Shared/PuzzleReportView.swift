import SwiftUI

// MARK: - Report Button (placed in game views after done badge)
struct PuzzleReportButton: View {
    @EnvironmentObject var state: GameState
    let game: GameType

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    var body: some View {
        Button {
            state.reportGameType = game
            state.showPuzzleReport = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "flag")
                    .font(.system(size: 11))
                Text("Report an issue")
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(theme.t4)
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }
}

// MARK: - Report Sheet
struct PuzzleReportView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    @State private var issueType: String = "Wrong answer"
    @State private var details: String = ""

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    private let issueTypes = [
        "Wrong answer",
        "Clue is unclear",
        "Multiple valid answers",
        "Other"
    ]

    var body: some View {
        ZStack {
            theme.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 0) {
                    // Handle
                    HStack { Spacer()
                        RoundedRectangle(cornerRadius: 2)
                            .fill(theme.border2)
                            .frame(width: 36, height: 4)
                        Spacer()
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                    Text("REPORT PUZZLE ISSUE")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    Text("\(state.reportGameType.label) \u{00B7} Day \(state.dayIndex + 1)")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(theme.t4)
                        .padding(.bottom, 6)

                    Text("If this puzzle has an error, we'll fix it\nand correct your stats automatically.")
                        .font(.system(size: 13))
                        .foregroundColor(theme.t4)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 20)

                    // Issue type
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ISSUE TYPE")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(1.4)
                            .foregroundColor(theme.t4)

                        ForEach(issueTypes, id: \.self) { type in
                            Button {
                                issueType = type
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: issueType == type ? "circle.inset.filled" : "circle")
                                        .foregroundColor(issueType == type ? GameColors.accent : theme.t4)
                                        .font(.system(size: 16))
                                    Text(type)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(theme.t2)
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 16)

                    // Details
                    VStack(alignment: .leading, spacing: 8) {
                        Text("DETAILS (OPTIONAL)")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(1.4)
                            .foregroundColor(theme.t4)

                        TextField("Describe the issue...", text: $details, axis: .vertical)
                            .font(.system(size: 15))
                            .foregroundColor(theme.t1)
                            .padding(12)
                            .lineLimit(3...6)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(theme.surface2)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(theme.border, lineWidth: 1)
                            )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 24)

                    // Send button
                    Button(action: submitReport) {
                        Text("SEND REPORT")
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
                    .padding(.bottom, 8)

                    Button(action: { dismiss() }) {
                        Text("CANCEL")
                            .font(.system(size: 13, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(theme.t4)
                            .frame(maxWidth: .infinity)
                            .frame(height: 40)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
    }

    private func submitReport() {
        let game = state.reportGameType
        let subject = "QWIXEN Puzzle Report: \(game.label) Day \(state.dayIndex + 1)"
        let body = """
        Game: \(game.label)
        Day: \(state.dayIndex + 1)
        Date: \(state.dateString)
        Issue: \(issueType)
        Details: \(details.isEmpty ? "None provided" : details)
        Difficulty: \(state.difficulty.rawValue)
        """

        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let mailto = "mailto:qwixen@icloud.com?subject=\(encodedSubject)&body=\(encodedBody)"

        if let url = URL(string: mailto) {
            UIApplication.shared.open(url)
        }

        HapticManager.success()
        state.showToast("Thanks for reporting!")
        dismiss()
    }
}
