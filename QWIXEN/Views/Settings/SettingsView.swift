import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss
    @State private var showInsuranceConfirm = false
    @State private var showPrivacyPolicy = false
    @State private var showResetArchiveConfirm = false

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }

    private var customPickerColor: Color {
        if state.accentColor.hasPrefix("#"), state.accentColor.count == 7 {
            return Color(hex: String(state.accentColor.dropFirst()))
        }
        return Color(hex: "A78BFA")
    }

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

                    // Title
                    Text("SETTINGS")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 20)

                    // THEME
                    sectionTitle("THEME")
                    HStack(spacing: 8) {
                        themeSwatch("dark",     "Dark",   Color(hex: "111117"), textColor: Color(hex: "9090A0"))
                        themeSwatch("light",    "Light",  Color(hex: "F5F4F0"), textColor: Color(hex: "3D3C52"))
                        themeSwatch("oled",     "OLED",   .black,              textColor: Color(hex: "9090A0"))
                        themeSwatch("midnight", "Night",  Color(hex: "0B1120"), textColor: Color(hex: "8090B0"))
                        themeSwatch("forest",   "Forest", Color(hex: "0C1410"), textColor: Color(hex: "80A090"))
                    }
                    .padding(.bottom, 12)

                    // ACCENT COLOR
                    sectionTitle("ACCENT COLOR")
                    if !state.qwixenPlus {
                        Text("Requires QWIXEN+")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(theme.t4)
                            .padding(.bottom, 4)
                    }
                    HStack(spacing: 10) {
                        accentDot(value: "", isGradient: true, label: "Auto")
                        accentDot(value: "#A78BFA", color: Color(hex: "A78BFA"))
                        accentDot(value: "#F59E0B", color: Color(hex: "F59E0B"))
                        accentDot(value: "#06B6D4", color: Color(hex: "06B6D4"))
                        accentDot(value: "#F43F5E", color: Color(hex: "F43F5E"))
                        accentDot(value: "#84CC16", color: Color(hex: "84CC16"))
                    }
                    .opacity(state.qwixenPlus ? 1.0 : 0.5)
                    .padding(.bottom, 8)

                    // Full color picker for QWIXEN+ subscribers
                    ColorPicker("Custom Color", selection: Binding(
                        get: { customPickerColor },
                        set: { newColor in
                            guard state.qwixenPlus else {
                                state.showPlusUpsell = true
                                return
                            }
                            let hex = newColor.toHex()
                            state.accentColor = hex
                            state.updateCustomAccent()
                            state.save()
                        }
                    ), supportsOpacity: false)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(theme.t3)
                    .tint(GameColors.accent)
                    .opacity(state.qwixenPlus ? 1.0 : 0.5)
                    .padding(.bottom, 12)

                    // ACCESSIBILITY
                    sectionTitle("ACCESSIBILITY")
                    
                    // High Contrast Mode
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("High Contrast")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(theme.t2)
                            Text("Improves text visibility")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(theme.t4)
                        }
                        Spacer()
                        Toggle("", isOn: $state.highContrast)
                            .tint(GameColors.accent)
                            .labelsHidden()
                            .onChange(of: state.highContrast) { _ in
                                state.save()
                            }
                    }
                    .padding(.vertical, 14)
                    
                    Divider().background(theme.border)

                    // DIFFICULTY
                    sectionTitle("DIFFICULTY")
                    HStack(spacing: 0) {
                        diffOption(.casual)
                        diffOption(.challenge)
                        diffOption(.extreme)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(theme.border, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.bottom, 4)

                    Text(state.difficulty.descriptionText)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(theme.t4)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 8)

                    // QWIXEN+ STATUS
                    HStack {
                        HStack(spacing: 6) {
                            Text("QWIXEN+")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(GameColors.accent)
                            Text(state.qwixenPlus ? "Active" : "Off")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(theme.t3)
                        }
                        Spacer()
                        if !state.qwixenPlus {
                            Button("Subscribe") {
                                state.showPlusUpsell = true
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(GameColors.accent)
                        }
                        #if DEBUG
                        Toggle("", isOn: $state.qwixenPlus)
                            .tint(GameColors.accent)
                            .labelsHidden()
                            .onChange(of: state.qwixenPlus) { newValue in
                                if !newValue {
                                    if state.difficulty == .extreme {
                                        state.difficulty = .challenge
                                    }
                                    if state.activeGame == .grid {
                                        state.activeGame = .clue
                                    }
                                }
                                state.save()
                            }
                        #endif
                    }
                    .padding(.vertical, 14)

                    Divider().background(theme.border)

                    // QWIXEN+ SECTION
                    sectionTitle("QWIXEN+")

                    premiumRow("Detailed Stats") {
                        state.showDetailedStats = true
                    }
                    premiumRow("Archive") {
                        state.showArchive = true
                    }

                    // Reset Archive
                    if state.qwixenPlus {
                        Button {
                            showResetArchiveConfirm = true
                        } label: {
                            HStack {
                                Text("Reset Archive Progress")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(theme.t4)
                                Spacer()
                                Text("\u{203A}")
                                    .font(.system(size: 20))
                                    .foregroundColor(theme.t4)
                            }
                            .padding(.vertical, 13)
                            .overlay(alignment: .bottom) {
                                Divider().background(theme.border)
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    // Streak Insurance
                    streakInsuranceSection

                    // Restore Purchases
                    Button(action: {
                        Task {
                            await StoreManager.shared.restorePurchases()
                            state.showToast(StoreManager.shared.isSubscribed ? "Subscription restored!" : "No active subscription found")
                        }
                    }) {
                        HStack {
                            Text("Restore Purchases")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(theme.t2)
                            Spacer()
                            Text("\u{203A}")
                                .font(.system(size: 20))
                                .foregroundColor(theme.t4)
                        }
                        .padding(.vertical, 13)
                    }
                    .buttonStyle(.plain)

                    Divider().background(theme.border)

                    // Footer
                    VStack(alignment: .leading, spacing: 4) {
                        Text("QWIXEN \u{00B7} Daily Word Puzzles")
                            .font(.system(size: 12))
                            .foregroundColor(theme.t4)
                        Text("New puzzles every day at midnight.")
                            .font(.system(size: 12))
                            .foregroundColor(theme.t4)
                        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
                           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                            Text("Version \(version) (\(build))")
                                .font(.system(size: 11))
                                .foregroundColor(theme.t4.opacity(0.6))
                                .padding(.top, 2)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 8)

                    Button("Privacy Policy") {
                        showPrivacyPolicy = true
                    }
                    .font(.system(size: 12))
                    .foregroundColor(theme.t3)
                    .underline()
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
        .sheet(isPresented: $state.showDetailedStats) {
            DetailedStatsView().environmentObject(state)
        }
        .sheet(isPresented: $state.showArchive) {
            ArchiveView().environmentObject(state)
        }
        .sheet(isPresented: $showPrivacyPolicy) {
            PrivacyPolicyView().environmentObject(state)
        }
        .alert("Restore Streak", isPresented: $showInsuranceConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Restore") { state.applyStreakInsurance() }
        } message: {
            Text("Restore your \(state.previousStreak)-day streak? You get 1 free save per week.")
        }
        .alert("Reset Archive Progress", isPresented: $showResetArchiveConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                state.resetArchiveProgress()
            }
        } message: {
            Text("This will clear all archived puzzle completions so you can replay them fresh. Today's progress is not affected.")
        }
    }

    // MARK: - Components

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .heavy))
            .tracking(1.4)
            .foregroundColor(theme.t4)
            .padding(.top, 18)
            .padding(.bottom, 8)
    }

    private func themeSwatch(_ name: String, _ label: String, _ bg: Color, textColor: Color? = nil) -> some View {
        let isSelected = state.theme == name
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                state.theme = name
                state.save()
            }
        } label: {
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(bg)
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? GameColors.green : theme.border2, lineWidth: isSelected ? 2.5 : 2)
                    )
                    .overlay {
                        Text(label.uppercased())
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(0.6)
                            .foregroundColor(textColor ?? theme.t3)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .dynamicTypeSize(...DynamicTypeSize.large)
                    }

                if isSelected {
                    ZStack {
                        Circle().fill(GameColors.green).frame(width: 16, height: 16)
                        Text("\u{2713}")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color.white)
                    }
                    .offset(x: 2, y: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func accentDot(value: String, isGradient: Bool = false, color: Color = .clear, label: String? = nil) -> some View {
        let isSelected = state.accentColor == value
        return Button {
            guard state.qwixenPlus else {
                state.showPlusUpsell = true
                return
            }
            state.accentColor = value
            state.updateCustomAccent()
            state.save()
        } label: {
            ZStack {
                if isGradient {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [GameType.link.color, GameType.clue.color, GameType.bond.color],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                } else {
                    Circle()
                        .fill(color)
                        .frame(width: 36, height: 36)
                }

                if let label = label {
                    Text(label)
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(theme.t1)
                }
            }
            .overlay(
                Circle()
                    .stroke(isSelected ? theme.t1 : Color.clear, lineWidth: 2)
                    .padding(isSelected ? -2 : 0)
            )
        }
        .buttonStyle(.plain)
    }

    private func diffOption(_ tier: DifficultyTier) -> some View {
        let isSelected = state.difficulty == tier
        let isLocked = tier.requiresPlus && !state.qwixenPlus

        return Button {
            guard !isLocked else {
                state.showToast("QWIXEN+ required")
                return
            }
            // Only allow change if no games done today
            let anyDone = state.todaysGames.contains { state.done[$0.rawValue] == true }
            if anyDone {
                state.showToast("Cannot change mid-day")
                return
            }
            withAnimation(.easeInOut(duration: 0.15)) {
                state.difficulty = tier
                state.save()
            }
        } label: {
            HStack(spacing: 2) {
                Text(tier.label)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(0.6)
                if isLocked {
                    Text("\u{1F512}")
                        .font(.system(size: 13))
                }
            }
            .foregroundColor(isSelected ? theme.bg : (isLocked ? theme.t4.opacity(0.5) : theme.t4))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? GameColors.green : theme.surface)
        }
        .buttonStyle(.plain)
    }

    private func premiumRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            guard state.qwixenPlus else {
                state.showPlusUpsell = true
                return
            }
            action()
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(state.qwixenPlus ? theme.t2 : theme.t4)
                Spacer()
                if state.qwixenPlus {
                    Text("\u{203A}")
                        .font(.system(size: 20))
                        .foregroundColor(theme.t4)
                } else {
                    Text("\u{1F512}")
                        .font(.system(size: 14))
                }
            }
            .padding(.vertical, 13)
            .overlay(alignment: .bottom) {
                Divider().background(theme.border)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Streak Insurance Section
    @ViewBuilder
    private var streakInsuranceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Streak Insurance")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(state.qwixenPlus ? theme.t2 : theme.t4)
                Spacer()
                if !state.qwixenPlus {
                    Text("\u{1F512}")
                        .font(.system(size: 14))
                }
            }

            if state.qwixenPlus {
                if state.streakInsuranceAvailable {
                    // State B: Streak broken, insurance available
                    VStack(alignment: .leading, spacing: 10) {
                        Text("YOUR \(state.previousStreak)-DAY STREAK CAN BE SAVED")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(0.8)
                            .foregroundColor(GameColors.accent)

                        Button {
                            showInsuranceConfirm = true
                        } label: {
                            Text("RESTORE MY STREAK")
                                .font(.system(size: 14, weight: .heavy))
                                .tracking(0.8)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 42)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(GameColors.accent)
                                )
                        }
                    }
                } else if state.streakInsuranceUsedThisWeek {
                    // State C: Already used this week
                    Text("Used this week \u{00B7} Resets in \(state.daysUntilInsuranceReset) day\(state.daysUntilInsuranceReset == 1 ? "" : "s")")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(theme.t4)
                } else {
                    // State A: Streak is fine
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.shield.fill")
                            .font(.system(size: 12))
                            .foregroundColor(GameColors.green)
                        Text("Your streak is protected")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(GameColors.green)
                    }
                    Text("1 free save per week. If you miss a day, use it to restore your streak.")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(theme.t4)
                        .lineSpacing(2)
                }
            } else {
                Text("Protect your streak if you miss a day.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(theme.t4)
            }
        }
        .padding(.vertical, 14)
    }
}
