import SwiftUI
import StoreKit

struct QWIXENPlusUpsellView: View {
    @EnvironmentObject var state: GameState
    @EnvironmentObject var storeManager: StoreManager
    @Environment(\.dismiss) var dismiss

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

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
                    .padding(.bottom, 28)

                    // GRID icon
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 44, weight: .medium))
                        .foregroundColor(GameType.grid.color)
                        .padding(.bottom, 14)

                    // Title
                    Text("QWIXEN+")
                        .font(.system(size: 28, weight: .heavy))
                        .tracking(3)
                        .foregroundColor(GameColors.accent)
                        .padding(.bottom, 6)

                    // Description
                    Text("Unlock the full experience")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(theme.t3)
                        .padding(.bottom, 28)

                    // Preview mockup
                    gridPreview
                        .padding(.bottom, 28)

                    // Feature bullets
                    VStack(alignment: .leading, spacing: 12) {
                        featureBullet("5 games daily with GRID", icon: "square.grid.2x2")
                        featureBullet("Archive \u{2014} replay past puzzles", icon: "clock.arrow.circlepath")
                        featureBullet("Extreme mode \u{2014} 3 guesses, no hints", icon: "flame")
                        featureBullet("Detailed stats & timer", icon: "chart.bar")
                        featureBullet("Custom accent colors", icon: "paintpalette")
                        featureBullet("Streak insurance", icon: "shield.checkered")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 32)

                    // Free trial callout
                    Text("Try free for 7 days")
                        .font(.system(size: 18, weight: .heavy))
                        .tracking(0.6)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    Text("Then just $0.99/month. Cancel anytime.")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(theme.t3)
                        .padding(.bottom, 20)

                    // Purchase buttons
                    if storeManager.products.isEmpty {
                        ProgressView()
                            .padding(.bottom, 14)
                    } else {
                        VStack(spacing: 10) {
                            // Monthly with free trial (primary)
                            if let monthly = storeManager.monthlyProduct {
                                purchaseButton(
                                    product: monthly,
                                    label: "Start Free Trial",
                                    subtitle: "7 days free, then \(monthly.displayPrice)/month",
                                    isPrimary: true
                                )
                            }

                            // Annual (best value)
                            if let annual = storeManager.annualProduct {
                                purchaseButton(
                                    product: annual,
                                    label: "Annual \u{2014} \(annual.displayPrice)/year",
                                    subtitle: "Save 33%",
                                    isPrimary: false
                                )
                            }
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 14)
                    }

                    // Restore Purchases
                    Button(action: {
                        Task { await storeManager.restorePurchases() }
                    }) {
                        Text("Restore Purchases")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.t3)
                            .underline()
                    }
                    .padding(.bottom, 8)

                    // Close
                    Button(action: { dismiss() }) {
                        Text("Maybe Later")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.t4)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
        .onAppear {
            Task { await storeManager.loadProducts() }
        }
    }

    // MARK: - Purchase Button
    private func purchaseButton(product: Product, label: String, subtitle: String?, isPrimary: Bool) -> some View {
        Button(action: {
            Task {
                storeManager.purchaseError = false
                let success = await storeManager.purchase(product)
                if success {
                    dismiss()
                } else if storeManager.purchaseError {
                    state.showToast("Purchase failed. Try again.")
                }
            }
        }) {
            VStack(spacing: 4) {
                Text(label)
                    .font(.system(size: 15, weight: .bold))
                    .tracking(0.4)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .opacity(0.8)
                }
            }
            .foregroundColor(isPrimary ? .white : theme.t2)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isPrimary ? GameColors.accent : theme.surface2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isPrimary ? Color.clear : theme.border2, lineWidth: 1)
            )
        }
        .disabled(storeManager.purchaseInProgress)
        .opacity(storeManager.purchaseInProgress ? 0.6 : 1.0)
    }

    // MARK: - Grid Preview Mockup
    private var gridPreview: some View {
        let words = ["APPLE", "GRAPE", "MANGO", "JAZZ", "BLUES", "SWING", "HAWK", "EAGLE", "ROBIN", "PEACH", "ROCK", "WREN"]
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 4)

        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(words, id: \.self) { word in
                Text(word)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(0.4)
                    .foregroundColor(theme.t2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(theme.border, lineWidth: 1)
                    )
            }
        }
        .padding(.horizontal, 32)
        .opacity(0.7)
    }

    private func featureBullet(_ text: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(GameColors.accent)
                .frame(width: 20)
            Text(text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(theme.t2)
        }
    }
}
