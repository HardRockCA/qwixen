import SwiftUI

struct StatsView: View {
    @EnvironmentObject var state: GameState
    @Environment(\.dismiss) var dismiss

    private var theme: AppTheme { AppTheme.theme(for: state.theme, highContrast: state.highContrast) }
    private var stats: QWIXENStats { state.stats }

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
                    Text("STATISTICS")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(theme.t1)
                        .padding(.bottom, 20)

                    // Summary boxes
                    HStack(spacing: 16) {
                        statBox(value: stats.played, label: "Played")
                        statBox(value: stats.winPercent, label: "Win %")
                        statBox(value: stats.streak, label: "Streak")
                        statBox(value: stats.maxStreak, label: "Max")
                    }
                    .padding(.bottom, 24)

                    // Guess distribution
                    VStack(alignment: .leading, spacing: 10) {
                        Text("GUESS DISTRIBUTION")
                            .font(.system(size: 12, weight: .heavy))
                            .tracking(1.4)
                            .foregroundColor(theme.t4)

                        let keys = ["1", "2", "3", "4", "5", "X"]
                        let maxVal = keys.compactMap({ stats.dist[$0] }).max() ?? 0

                        ForEach(keys, id: \.self) { key in
                            distRow(label: key, count: stats.dist[key] ?? 0, maxVal: maxVal, isX: key == "X")
                        }
                    }
                    .padding(.bottom, 24)

                    // Calendar heatmap
                    calendarHeatmap
                        .padding(.bottom, 24)

                    // Close button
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

    // MARK: - Calendar Heatmap (Last 30 Days)
    private var calendarHeatmap: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("LAST 30 DAYS")
                .font(.system(size: 12, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(theme.t4)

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
            .padding(.bottom, 2)

            // Build 30-day grid
            let cells = buildCalendarCells()
            let rows = cells.chunked(into: 7)

            ForEach(0..<rows.count, id: \.self) { rowIdx in
                HStack(spacing: 4) {
                    ForEach(0..<rows[rowIdx].count, id: \.self) { colIdx in
                        let cell = rows[rowIdx][colIdx]
                        calendarCell(cell)
                            .frame(maxWidth: .infinity)
                    }
                    // Pad incomplete rows
                    if rows[rowIdx].count < 7 {
                        ForEach(0..<(7 - rows[rowIdx].count), id: \.self) { _ in
                            Color.clear.frame(height: 32)
                                .frame(maxWidth: .infinity)
                        }
                    }
                }
            }

            // Legend
            HStack(spacing: 12) {
                legendDot(color: GameColors.green, label: "All won")
                legendDot(color: Color(hex: "F59E0B"), label: "Partial")
                legendDot(color: GameColors.red, label: "Lost")
                legendDot(color: theme.surface3, label: "No play")
            }
            .padding(.top, 4)
        }
    }

    private func legendDot(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(theme.t4)
        }
    }

    private struct CalendarCell {
        let dateKey: String
        let dayNumber: Int
        let isToday: Bool
        let isEmpty: Bool // padding cell
        let result: DayResult?
    }

    private func buildCalendarCells() -> [CalendarCell] {
        var cells: [CalendarCell] = []

        // Start from 29 days ago through today
        let todayIdx = state.dayIndex
        let startIdx = max(0, todayIdx - 29)

        // Find the weekday of the start date to pad to Sunday
        let startSeconds = GameState.epoch.timeIntervalSince1970 + Double(startIdx) * 86400
        let startDate = Date(timeIntervalSince1970: startSeconds)
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let startWeekday = cal.component(.weekday, from: startDate) // 1=Sun

        // Pad with empty cells to align to Sunday
        for _ in 0..<(startWeekday - 1) {
            cells.append(CalendarCell(dateKey: "", dayNumber: 0, isToday: false, isEmpty: true, result: nil))
        }

        // Add actual days
        for idx in startIdx...todayIdx {
            let dateKey = state.calendarDateKey(for: idx)
            let seconds = GameState.epoch.timeIntervalSince1970 + Double(idx) * 86400
            let date = Date(timeIntervalSince1970: seconds)
            let dayNum = cal.component(.day, from: date)
            let result = state.stats.calendar[dateKey]

            cells.append(CalendarCell(
                dateKey: dateKey,
                dayNumber: dayNum,
                isToday: idx == todayIdx,
                isEmpty: false,
                result: result
            ))
        }

        return cells
    }

    private func calendarCell(_ cell: CalendarCell) -> some View {
        Group {
            if cell.isEmpty {
                Color.clear.frame(height: 32)
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(cellColor(for: cell.result))
                        .frame(height: 32)

                    Text("\(cell.dayNumber)")
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(cell.result != nil ? .white : theme.t4)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(cell.isToday ? GameColors.green : Color.clear, lineWidth: 2)
                )
            }
        }
    }

    private func cellColor(for result: DayResult?) -> Color {
        guard let r = result, r.played > 0 else { return theme.surface3.opacity(0.3) }
        if r.won == r.played { return GameColors.green }
        if r.won > 0 { return Color(hex: "F59E0B") } // amber for partial
        return GameColors.red
    }

    // MARK: - Stat Box
    private func statBox(value: Int, label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.system(size: 28, weight: .bold, design: .monospaced))
                .foregroundColor(theme.t1)
            Text(label.uppercased())
                .font(.system(size: 12, weight: .bold))
                .tracking(0.8)
                .foregroundColor(theme.t4)
        }
        .frame(minWidth: 56)
    }

    // MARK: - Distribution Row
    private func distRow(label: String, count: Int, maxVal: Int, isX: Bool) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(theme.t3)
                .frame(width: 18, alignment: .trailing)

            GeometryReader { geo in
                let pct = maxVal > 0 ? max(0.08, CGFloat(count) / CGFloat(maxVal)) : 0.08
                RoundedRectangle(cornerRadius: 4)
                    .fill(barColor(isX: isX, count: count))
                    .frame(width: geo.size.width * pct, height: 22)
                    .overlay(alignment: .trailing) {
                        Text("\(count)")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.trailing, 6)
                    }
            }
            .frame(height: 22)
        }
    }

    private func barColor(isX: Bool, count: Int) -> Color {
        if isX { return count > 0 ? GameColors.red : theme.surface3 }
        return count > 0 ? GameColors.green : theme.surface3
    }
}

// MARK: - Array chunking helper
extension Array {
    func chunked(into size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}
