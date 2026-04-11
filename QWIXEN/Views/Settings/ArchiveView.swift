import SwiftUI

struct ArchiveView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss
    @State private var displayedMonth = Date()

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
                    .padding(.bottom, 20)

                    // Title
                    Text("ARCHIVE")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 4)

                    // Month navigation
                    HStack(spacing: 16) {
                        Button(action: {
                            changeMonth(by: -1)
                        }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(canGoBack ? theme.t2 : theme.t4.opacity(0.3))
                        }
                        .disabled(!canGoBack)

                        Text(monthYearString(for: displayedMonth))
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(theme.t4)
                            .frame(width: 140)

                        Button(action: {
                            changeMonth(by: 1)
                        }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(canGoForward ? theme.t2 : theme.t4.opacity(0.3))
                        }
                        .disabled(!canGoForward)
                    }
                    .padding(.bottom, 20)

                    // Current offset indicator
                    if state.isArchiveMode {
                        HStack(spacing: 8) {
                            Text("Viewing Day \(state.dayIndex)")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(GameColors.accent)

                            Button(action: {
                                state.exitArchiveMode()
                                state.showToast("Back to today")
                            }) {
                                Text("BACK TO TODAY")
                                    .font(.system(size: 12, weight: .heavy))
                                    .tracking(0.6)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(GameColors.accent)
                                    )
                            }
                        }
                        .padding(.bottom, 16)
                    }

                    // Calendar grid
                    calendarGrid
                        .padding(.bottom, 24)

                    // Description
                    Text("Tap a past day to replay its puzzles.")
                        .font(.system(size: 13))
                        .foregroundColor(theme.t4)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 24)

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
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 20)
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationBackground(theme.bg)
    }

    // MARK: - Month Navigation
    private func monthYearString(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: date)
    }

    private var canGoBack: Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let epochMonth = cal.dateComponents([.year, .month], from: GameState.epoch)
        let displayMonth = cal.dateComponents([.year, .month], from: displayedMonth)
        return (displayMonth.year!, displayMonth.month!) > (epochMonth.year!, epochMonth.month!)
    }

    private var canGoForward: Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let currentMonth = cal.dateComponents([.year, .month], from: Date())
        let displayMonth = cal.dateComponents([.year, .month], from: displayedMonth)
        return (displayMonth.year!, displayMonth.month!) < (currentMonth.year!, currentMonth.month!)
    }

    private func changeMonth(by offset: Int) {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        if let newDate = cal.date(byAdding: .month, value: offset, to: displayedMonth) {
            displayedMonth = newDate
        }
    }

    // MARK: - Calendar Grid
    private var calendarGrid: some View {
        VStack(spacing: 4) {
            // Day of week headers
            let dayLabels = ["S", "M", "T", "W", "T", "F", "S"]
            HStack(spacing: 4) {
                ForEach(0..<7, id: \.self) { i in
                    Text(dayLabels[i])
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(theme.t4)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)

            // Build days for displayed month
            let cells = buildMonthCells()
            let rows = cells.chunked(into: 7)

            ForEach(0..<rows.count, id: \.self) { rowIdx in
                HStack(spacing: 4) {
                    ForEach(0..<rows[rowIdx].count, id: \.self) { colIdx in
                        let cell = rows[rowIdx][colIdx]
                        archiveDayCell(cell)
                            .frame(maxWidth: .infinity)
                    }
                    // Pad incomplete rows
                    if rows[rowIdx].count < 7 {
                        ForEach(0..<(7 - rows[rowIdx].count), id: \.self) { _ in
                            Color.clear.frame(height: 40)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private struct ArchiveCell {
        let dayNumber: Int
        let dayIndex: Int // puzzle day index
        let isToday: Bool
        let isFuture: Bool
        let isBeforeEpoch: Bool
        let isEmpty: Bool
        let wasPlayed: Bool
        let allCompleted: Bool
    }

    private func buildMonthCells() -> [ArchiveCell] {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!

        let now = Date()
        let year = cal.component(.year, from: displayedMonth)
        let month = cal.component(.month, from: displayedMonth)

        guard let firstOfMonth = cal.date(from: DateComponents(year: year, month: month, day: 1)),
              let range = cal.range(of: .day, in: .month, for: firstOfMonth) else {
            return []
        }

        let firstWeekday = cal.component(.weekday, from: firstOfMonth) // 1=Sun

        var cells: [ArchiveCell] = []

        // Pad to start on Sunday
        for _ in 0..<(firstWeekday - 1) {
            cells.append(ArchiveCell(dayNumber: 0, dayIndex: 0, isToday: false, isFuture: false, isBeforeEpoch: false, isEmpty: true, wasPlayed: false, allCompleted: false))
        }

        let todayYear = cal.component(.year, from: now)
        let todayMonth = cal.component(.month, from: now)
        let todayDay = cal.component(.day, from: now)
        let todayDayIndex = state.dayIndex - state.debugDayOffset // true today
        let isCurrentMonth = year == todayYear && month == todayMonth

        for day in range {
            guard let date = cal.date(from: DateComponents(year: year, month: month, day: day)) else { continue }
            let epochDiff = cal.dateComponents([.day], from: cal.startOfDay(for: GameState.epoch), to: cal.startOfDay(for: date)).day ?? 0
            let idx = max(0, epochDiff)

            let isToday = isCurrentMonth && day == todayDay
            let isFuture = idx > todayDayIndex
            let isBeforeEpoch = epochDiff < 0
            let dateKey = state.calendarDateKey(for: idx)
            let dayResults = state.stats.dayGameResults[dateKey]
            let wasPlayed = dayResults != nil && !(dayResults?.isEmpty ?? true)

            // Check if all games for that day were completed
            // Free users have 4 games, QWIXEN+ has 5
            let expectedGames = state.qwixenPlus ? 5 : 4
            let completedGames = dayResults?.count ?? 0
            let allCompleted = completedGames >= expectedGames

            cells.append(ArchiveCell(
                dayNumber: day,
                dayIndex: idx,
                isToday: isToday,
                isFuture: isFuture,
                isBeforeEpoch: isBeforeEpoch,
                isEmpty: false,
                wasPlayed: wasPlayed,
                allCompleted: allCompleted
            ))
        }

        return cells
    }

    private func archiveDayCell(_ cell: ArchiveCell) -> some View {
        Group {
            if cell.isEmpty {
                Color.clear.frame(height: 40)
            } else {
                Button(action: {
                    guard !cell.isFuture && !cell.isToday && !cell.isBeforeEpoch else { return }
                    loadArchiveDay(cell.dayIndex)
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(theme.surface2)
                            .frame(height: 40)

                        VStack(spacing: 2) {
                            Text("\(cell.dayNumber)")
                                .font(.system(size: 14, weight: cell.isToday ? .bold : .medium))
                                .foregroundColor(cell.isFuture || cell.isBeforeEpoch ? theme.t4.opacity(0.3) : theme.t2)

                            if cell.allCompleted {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 8, weight: .black))
                                    .foregroundColor(GameColors.green)
                            } else if cell.wasPlayed {
                                Circle()
                                    .fill(GameColors.green.opacity(0.6))
                                    .frame(width: 5, height: 5)
                            }
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(cell.isToday ? GameColors.green : Color.clear, lineWidth: 2)
                    )
                }
                .disabled(cell.isFuture || cell.isBeforeEpoch)
                .buttonStyle(.plain)
            }
        }
    }

    private func loadArchiveDay(_ targetDayIndex: Int) {
        state.enterArchiveMode(targetDayIndex: targetDayIndex)
        state.showToast("Loaded archive day")
        dismiss()
    }
}
