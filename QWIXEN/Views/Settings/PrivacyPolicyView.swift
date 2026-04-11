import SwiftUI

struct PrivacyPolicyView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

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

                    Text("PRIVACY POLICY")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    Text("Last updated: April 2026")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.t4)
                        .padding(.bottom, 20)

                    policySection("Data Collection",
                        "QWIXEN does not collect, store, or transmit any personal data to external servers. All game progress, statistics, and preferences are stored locally on your device using standard app storage.")

                    policySection("Analytics",
                        "QWIXEN does not use any third-party analytics, tracking, or advertising frameworks. No usage data is shared with anyone.")

                    policySection("Puzzle Reports",
                        "If you submit a puzzle report, it is saved locally on your device. No report data is transmitted externally.")

                    policySection("In-App Purchases",
                        "QWIXEN+ subscriptions are processed entirely through Apple's App Store. QWIXEN does not have access to your payment information.")

                    policySection("Third-Party Services",
                        "QWIXEN does not integrate with any third-party services, SDKs, or APIs beyond Apple's standard frameworks.")

                    policySection("Children's Privacy",
                        "QWIXEN does not knowingly collect any information from children. The app contains no user accounts, social features, or data collection mechanisms.")

                    policySection("Changes",
                        "This privacy policy may be updated in future app versions. Any changes will be reflected here with an updated date.")

                    // Close
                    Button(action: { dismiss() }) {
                        Text("CLOSE")
                            .font(.system(size: 13, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(theme.t2)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.surface2)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.border2, lineWidth: 1)
                            )
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
    }

    private func policySection(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(theme.t2)
            Text(body)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(theme.t3)
                .lineSpacing(3)
        }
        .padding(.bottom, 16)
    }
}
