import SwiftUI
import Combine

// MARK: - GameType
enum GameType: String, CaseIterable, Identifiable {
    case clue, bond, grid, flip, prism, link, ghost, faux

    var id: String { rawValue }

    var label: String {
        switch self {
        case .clue:  return "CLUE"
        case .bond:  return "BOND"
        case .grid:  return "GRID"
        case .flip:  return "FLIP"
        case .prism: return "PRISM"
        case .link:  return "LINK"
        case .ghost: return "GHOST"
        case .faux:  return "FAUX"
        }
    }

    var color: Color {
        switch self {
        case .clue:  return Color(hex: "3B82F6")
        case .bond:  return Color(hex: "8B5CF6")
        case .grid:  return Color(hex: "F59E0B")
        case .flip:  return Color(hex: "22C55E")
        case .prism: return Color(hex: "EC4899")
        case .link:  return Color(hex: "DC2626")
        case .ghost: return Color(hex: "67E8F9")
        case .faux:  return Color(hex: "FB923C")
        }
    }

    var iconName: String {
        switch self {
        case .clue:  return "rectangle.portrait.on.rectangle.portrait"
        case .bond:  return "circle.grid.cross"
        case .grid:  return "square.grid.2x2"
        case .flip:  return "arrow.left.arrow.right"
        case .prism: return "triangle"
        case .link:  return "link"
        case .ghost: return "eye.slash"
        case .faux:  return "ear"
        }
    }

    var pillDescription: String {
        switch self {
        case .clue:  return "Clues point to one word"
        case .bond:  return "One word bonds them all"
        case .grid:  return "Group words, find the link"
        case .flip:  return "A word and its reverse"
        case .prism: return "Hidden meanings in common"
        case .link:  return "Bridge two words with one"
        case .ghost: return "A word riddle in disguise"
        case .faux:  return "Spot the fake word"
        }
    }

    var helpHow: String {
        switch self {
        case .clue:  return "All four clues describe the exact same word. Read them all, then type the word they share."
        case .bond:  return "Find the one word that bonds all five together — it attaches before or after each word to form a compound."
        case .grid:  return "Find 3 hidden groups of 4 words. Tap words to select them, then submit your group. Wrong guesses cost a life."
        case .flip:  return "One word fits the left clue. Spelled backwards, it fits the right clue. Type the left-side word."
        case .prism: return "Each word has a secret second meaning. All four secret meanings share the same hidden word. Find it."
        case .link:  return "Find the one word that bridges both sides. It must form a real compound word with each side."
        case .ghost: return "A word is hiding. Riddle-like clues describe its letter structure — anagrams, hidden words, and letter tricks. Crack the riddles to find it."
        case .faux:  return "One word in the sentence sounds wrong — a sneaky homophone swap. Tap the fake word, then type the correct spelling."
        }
    }

    var helpExample: String {
        switch self {
        case .clue:  return "A river crossing \u{00B7} A tooth filling \u{00B7} Dental work \u{00B7} San Francisco landmark \u{2192} BRIDGE"
        case .bond:  return "OVERtake \u{00B7} OVERthrow \u{00B7} OVERlook \u{00B7} OVERhear \u{00B7} OVERsee \u{2192} OVER"
        case .grid:  return "APPLE \u{00B7} GRAPE \u{00B7} MANGO \u{00B7} PEACH \u{2192} Fruits (one of 3 hidden groups)"
        case .flip:  return "\"A heavenly body\" \u{2192} STAR \u{00B7} spelled backwards \u{2192} RATS"
        case .prism: return "POOL \u{00B7} BANK \u{00B7} CURRENT \u{00B7} MOUTH \u{2192} all secretly relate to RIVER"
        case .link:  return "SKIN + CARE + TAKER \u{2192} SKINCARE & CARETAKER"
        case .ghost: return "\"Rearrange what's beneath your feet\" \u{2192} EARTH \u{2192} HEART"
        case .faux:  return "\"The chef prepared a delicious desert\" \u{2192} desert should be dessert"
        }
    }
}

// MARK: - GameState
class GameState: ObservableObject {
    // Epoch: March 24, 2026 UTC
    static let epoch: Date = {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        var c = DateComponents()
        c.year = 2026; c.month = 4; c.day = 1
        return cal.date(from: c)!
    }()

    @Published var activeGame: GameType = .clue
    @Published var difficulty: DifficultyTier = .challenge
    @Published var theme: String = "dark"
    @Published var accentColor: String = ""  // "" = auto
    @Published var highContrast: Bool = false  // High contrast mode for accessibility
    @Published var streak: Int = 0
    @Published var done: [String: Bool] = [:]
    @Published var results: [String: Int] = [:]
    @Published var qwixenPlus: Bool = false
    @Published var showTitleScreen: Bool = true

    // First-time intro cards
    @Published var seenIntros: Set<String> = []

    func hasSeenIntro(for game: GameType) -> Bool {
        seenIntros.contains(game.rawValue)
    }

    func markIntroSeen(for game: GameType) {
        seenIntros.insert(game.rawValue)
        var stored = UserDefaults.standard.stringArray(forKey: "qx_seen_intros") ?? []
        if !stored.contains(game.rawValue) {
            stored.append(game.rawValue)
            UserDefaults.standard.set(stored, forKey: "qx_seen_intros")
        }
    }

    // Debug: Day override for testing
    @Published var debugDayOffset: Int = 0 { // 0 = today, 1 = tomorrow, -1 = yesterday, etc.
        didSet { _dayIndexDirty = true }
    }
    @Published var devMode: Bool = false
    var devTapCount: Int = 0
    var devTapTimer: Date?

    // Archive replay mode — prevents corrupting today's progress
    @Published var isArchiveMode: Bool = false
    private var savedDone: [String: Bool] = [:]
    private var savedResults: [String: Int] = [:]
    private var savedActiveGame: GameType = .clue

    // Sheet presentation
    @Published var showHelp: Bool = false
    @Published var showStats: Bool = false
    @Published var showSettings: Bool = false
    @Published var showPlusUpsell: Bool = false
    @Published var showAllDone: Bool = false
    @Published var showPuzzleReport: Bool = false
    @Published var showStreakInsurancePrompt: Bool = false
    @Published var viewResetCounter: Int = 0
    var reportGameType: GameType = .clue

    // Input
    @Published var currentInput: String = ""

    // Toast
    @Published var toastMessage: String? = nil
    private var toastTimer: AnyCancellable?

    // Timer
    @Published var timerSeconds: Int = 0
    @Published var timerRunning: Bool = false
    private var timerCancellable: AnyCancellable?
    private var gameStartTimes: [String: Date] = [:]
    var todaySolveTimes: [String: Int] = [:] // game -> seconds for today

    // Stats persistence
    @Published var stats: QWIXENStats = QWIXENStats()

    // Weekly challenge
    @Published var weeklyStats: WeeklyChallengeStats = WeeklyChallengeStats()
    @Published var showWeeklyChallenge: Bool = false
    @Published var showArchive: Bool = false
    @Published var showDetailedStats: Bool = false

    // Streak insurance
    @Published var streakSavesUsed: Int = 0
    @Published var streakSaveWeek: Int = 0 // ISO week number when last used
    @Published var previousStreak: Int = 0 // streak value before it broke

    // MARK: - Day index (UTC-based, cached for performance)
    private var _cachedDayIndex: Int = -1
    private var _cachedDayDate: Date = .distantPast

    var dayIndex: Int {
        // Recalculate at most once per second
        let now = Date()
        if _cachedDayIndex >= 0 && now.timeIntervalSince(_cachedDayDate) < 1.0 && !_dayIndexDirty {
            return _cachedDayIndex
        }
        _dayIndexDirty = false
        _cachedDayDate = now
        let epochSeconds = GameState.epoch.timeIntervalSince1970
        let nowSeconds = now.timeIntervalSince1970
        let diff = Int(floor((nowSeconds - epochSeconds) / 86400.0))
        _cachedDayIndex = max(0, diff + debugDayOffset)
        return _cachedDayIndex
    }

    private var _dayIndexDirty = true

    // MARK: - Today's games (FLIP/PRISM rotation)
    // Weekday from epoch+dayIndex using pure arithmetic (no Calendar allocation)
    // Epoch April 1, 2026 = Wednesday = jsDow 3
    private var currentJsDow: Int {
        (3 + dayIndex % 7) % 7  // 0=Sun, 1=Mon, ..., 6=Sat
    }

    var isFlipDay: Bool {
        let dow = currentJsDow
        return dow % 2 == 1 || dow == 0  // Sun, Mon, Wed, Fri
    }

    var todaysGames: [GameType] {
        // FREE: CLUE, GHOST, FAUX, BOND (4 games, all daily)
        var games: [GameType] = [.clue, .ghost, .faux, .bond]
        // QWIXEN+: adds GRID, LINK, FLIP/PRISM (3 more)
        if qwixenPlus {
            games.append(.grid)
            games.append(.link)
            if isFlipDay {
                games.append(.flip)
            } else {
                games.append(.prism)
            }
        }
        return games
    }

    var allDone: Bool {
        todaysGames.allSatisfy { done[$0.rawValue] == true }
    }

    @Published var showGridUpsell: Bool = false

    // MARK: - Init
    init() {
        load()
    }

    // MARK: - Persistence
    func load() {
        let d = UserDefaults.standard
        let savedDay = d.integer(forKey: "qx_today")
        streak = d.integer(forKey: "qx_streak")

        if savedDay == dayIndex {
            if let doneData = d.dictionary(forKey: "qx_done") as? [String: Bool] {
                done = doneData
            }
            if let resultsData = d.dictionary(forKey: "qx_results") as? [String: Int] {
                results = resultsData
            }
            if let timesData = d.dictionary(forKey: "qx_solve_times") as? [String: Int] {
                todaySolveTimes = timesData
            }
        } else {
            done = [:]
            results = [:]
            if savedDay > 0 && savedDay < dayIndex - 1 {
                // Player missed at least one full day — break the streak
                if streak > 0 {
                    previousStreak = streak
                    d.set(previousStreak, forKey: "qx_prev_streak")
                }
                streak = 0
                d.set(0, forKey: "qx_streak")
            }
        }
        qwixenPlus = d.bool(forKey: "qx_plus")
        difficulty = DifficultyTier(rawValue: d.string(forKey: "qx_difficulty") ?? "challenge") ?? .challenge
        if difficulty == .extreme && !qwixenPlus { difficulty = .challenge }
        theme = d.string(forKey: "qx_theme") ?? "dark"
        accentColor = d.string(forKey: "qx_accent") ?? ""
        highContrast = d.bool(forKey: "qx_high_contrast")
        showTitleScreen = !d.bool(forKey: "qx_seen_splash")

        // Load stats
        if let statsData = d.data(forKey: "qx_stats"),
           let decoded = try? JSONDecoder().decode(QWIXENStats.self, from: statsData) {
            stats = decoded
        }

        // Load weekly challenge stats
        if let weeklyData = d.data(forKey: "qx_weekly"),
           let decoded = try? JSONDecoder().decode(WeeklyChallengeStats.self, from: weeklyData) {
            weeklyStats = decoded
        }

        // Load streak insurance
        streakSavesUsed = d.integer(forKey: "qx_streak_saves_used")
        streakSaveWeek = d.integer(forKey: "qx_streak_save_week")
        previousStreak = d.integer(forKey: "qx_prev_streak")

        // Load seen intros
        if let stored = d.stringArray(forKey: "qx_seen_intros") {
            seenIntros = Set(stored)
        }

        // Apply accent color override
        updateCustomAccent()

        // Apply any forgiven puzzle corrections
        applyForgivenPuzzles()

        // Show streak insurance prompt if applicable
        if streakInsuranceAvailable {
            showStreakInsurancePrompt = true
        }
    }

    func save() {
        // Don't persist game state while in archive mode — it would overwrite today's real data
        let d = UserDefaults.standard
        if !isArchiveMode {
            d.set(dayIndex, forKey: "qx_today")
            d.set(done, forKey: "qx_done")
            d.set(results, forKey: "qx_results")
            d.set(todaySolveTimes, forKey: "qx_solve_times")
        }
        d.set(streak, forKey: "qx_streak")
        d.set(difficulty.rawValue, forKey: "qx_difficulty")
        d.set(theme, forKey: "qx_theme")
        d.set(accentColor, forKey: "qx_accent")
        d.set(highContrast, forKey: "qx_high_contrast")
        d.set(qwixenPlus, forKey: "qx_plus")
        if let encoded = try? JSONEncoder().encode(stats) {
            d.set(encoded, forKey: "qx_stats")
        }
        if let weeklyEncoded = try? JSONEncoder().encode(weeklyStats) {
            d.set(weeklyEncoded, forKey: "qx_weekly")
        }
        d.set(streakSavesUsed, forKey: "qx_streak_saves_used")
        d.set(streakSaveWeek, forKey: "qx_streak_save_week")
        d.set(previousStreak, forKey: "qx_prev_streak")
    }

    // MARK: - Game completion
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    func completeGame(_ game: GameType, guesses: Int) {
        done[game.rawValue] = true
        results[game.rawValue] = guesses
        stopGameTimer(game)
        dismissKeyboard()
        guard !isArchiveMode else {
            // In archive mode, record the completion so it persists when stepping days
            let dateKey = calendarDateKey(for: dayIndex)
            var dayResults = stats.dayGameResults[dateKey] ?? [:]
            dayResults[game.rawValue] = guesses
            stats.dayGameResults[dateKey] = dayResults
            // Save stats (but not done/results which are today's state)
            if let encoded = try? JSONEncoder().encode(stats) {
                UserDefaults.standard.set(encoded, forKey: "qx_stats")
            }
            return
        }
        let solveTime = recordSolveTime(game)
        recordStat(game: game, guessCount: guesses, solveTime: solveTime)
        CommunityStatsManager.shared.submitResult(game: game.rawValue, dayIndex: dayIndex, guesses: guesses)
        checkStreak()
        save()
    }

    func loseGame(_ game: GameType) {
        done[game.rawValue] = true
        results[game.rawValue] = 0
        stopGameTimer(game)
        dismissKeyboard()
        guard !isArchiveMode else {
            let dateKey = calendarDateKey(for: dayIndex)
            var dayResults = stats.dayGameResults[dateKey] ?? [:]
            dayResults[game.rawValue] = 0
            stats.dayGameResults[dateKey] = dayResults
            if let encoded = try? JSONEncoder().encode(stats) {
                UserDefaults.standard.set(encoded, forKey: "qx_stats")
            }
            return
        }
        recordStat(game: game, guessCount: 0, solveTime: nil)
        CommunityStatsManager.shared.submitResult(game: game.rawValue, dayIndex: dayIndex, guesses: 0)
        checkStreak()
        save()
    }

    private func recordSolveTime(_ game: GameType) -> Int? {
        guard let start = gameStartTimes[game.rawValue] else { return nil }
        let time = Int(Date().timeIntervalSince(start))
        todaySolveTimes[game.rawValue] = time
        return time
    }

    private func checkStreak() {
        if allDone {
            // Only increment streak once per day to prevent double-counting
            let streakDayKey = "qx_streak_day"
            guard UserDefaults.standard.integer(forKey: streakDayKey) != dayIndex else { return }
            UserDefaults.standard.set(dayIndex, forKey: streakDayKey)
            streak += 1
            if previousStreak > 0 { previousStreak = 0 } // Clear stale break data
            save()
            // Show All Done overlay after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showAllDone = true
                // Also show GRID upsell for free users
                if !self.qwixenPlus {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.showGridUpsell = true
                    }
                }
            }
        }
    }

    // MARK: - Streak Insurance
    func applyStreakInsurance() {
        guard qwixenPlus else { return }
        guard streakInsuranceAvailable else { return }
        let cal = Calendar(identifier: .iso8601)
        let currentWeek = cal.component(.weekOfYear, from: Date())
        streak = previousStreak
        previousStreak = 0
        streakSaveWeek = currentWeek
        streakSavesUsed += 1
        HapticManager.success()
        showToast("\(streak)-day streak restored!")
        save()
    }

    /// Insurance is available when streak is broken and not yet used this week
    var streakInsuranceAvailable: Bool {
        guard qwixenPlus else { return false }
        guard streak == 0 && previousStreak > 0 else { return false }
        let cal = Calendar(identifier: .iso8601)
        let currentWeek = cal.component(.weekOfYear, from: Date())
        return streakSaveWeek != currentWeek
    }

    /// Whether insurance was already used this ISO week
    var streakInsuranceUsedThisWeek: Bool {
        let cal = Calendar(identifier: .iso8601)
        let currentWeek = cal.component(.weekOfYear, from: Date())
        return streakSaveWeek == currentWeek
    }

    /// Days until the next ISO week starts (Monday)
    var daysUntilInsuranceReset: Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let weekday = cal.component(.weekday, from: Date()) // 1=Sun, 2=Mon, ..., 7=Sat
        // Days until next Monday: Sun=1, Mon=7, Tue=6, Wed=5, Thu=4, Fri=3, Sat=2
        return weekday == 2 ? 7 : ((9 - weekday) % 7)
    }

    // MARK: - Archive Mode
    func enterArchiveMode(targetDayIndex: Int) {
        guard targetDayIndex >= 0 else { return }
        let todayDayIndex = dayIndex - debugDayOffset
        guard targetDayIndex < todayDayIndex else { return }
        // Only save today's state on first entry; skip if already in archive mode
        if !isArchiveMode {
            savedDone = done
            savedResults = results
            savedActiveGame = activeGame
        }
        let wasAlreadyInArchive = isArchiveMode
        isArchiveMode = true
        debugDayOffset = targetDayIndex - todayDayIndex
        currentInput = ""
        if !wasAlreadyInArchive {
            activeGame = .clue
        } else if !todaysGames.contains(activeGame) {
            // Current game doesn't exist on this day (FLIP/PRISM rotation)
            // Switch to the rotating game that IS available
            if activeGame == .flip { activeGame = .prism }
            else if activeGame == .prism { activeGame = .flip }
            else { activeGame = .clue }
        }

        // Load historical completion data for this archive day
        let dateKey = calendarDateKey(for: targetDayIndex)
        if let dayResults = stats.dayGameResults[dateKey] {
            var archiveDone: [String: Bool] = [:]
            var archiveResults: [String: Int] = [:]
            for (game, guessCount) in dayResults {
                archiveDone[game] = true
                archiveResults[game] = guessCount
            }
            done = archiveDone
            results = archiveResults
        } else {
            done = [:]
            results = [:]
        }
    }

    func resetArchiveProgress() {
        // Clear all past day completions — keeps today's progress and stats intact
        let todayDayIndex = dayIndex - debugDayOffset
        let todayKey = calendarDateKey(for: todayDayIndex)
        let todayResults = stats.dayGameResults[todayKey]
        let todayCalendar = stats.calendar[todayKey]

        // Clear all archive data
        stats.dayGameResults.removeAll()
        stats.calendar.removeAll()

        // Restore today's data
        if let todayResults = todayResults {
            stats.dayGameResults[todayKey] = todayResults
        }
        if let todayCalendar = todayCalendar {
            stats.calendar[todayKey] = todayCalendar
        }

        // Reset current view if in archive mode
        if isArchiveMode {
            done = [:]
            results = [:]
        }
        viewResetCounter += 1
        save()
        showToast("Archive progress reset")
    }

    func exitArchiveMode() {
        isArchiveMode = false
        debugDayOffset = 0
        done = savedDone
        results = savedResults
        activeGame = savedActiveGame
        savedDone = [:]
        savedResults = [:]
        currentInput = ""
    }

    // MARK: - Weekly Challenge
    var isSunday: Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal.component(.weekday, from: Date()) == 1
    }

    var weekIndex: Int {
        dayIndex / 7
    }

    var nextSundayDays: Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let today = cal.component(.weekday, from: Date())
        // weekday: 1=Sun, 2=Mon, ..., 7=Sat
        if today == 1 { return 0 }
        return 8 - today
    }

    // MARK: - Stats
    private func recordStat(game: GameType, guessCount: Int, solveTime: Int?) {
        stats.played += 1
        if guessCount > 0 {
            stats.won += 1
            let key = String(min(guessCount, 5))
            stats.dist[key] = (stats.dist[key] ?? 0) + 1
        } else {
            stats.dist["X"] = (stats.dist["X"] ?? 0) + 1
        }
        if streak > stats.maxStreak { stats.maxStreak = streak }
        stats.streak = streak

        // Per-game stats
        var mode = stats.modes[game.rawValue] ?? GameModeStats()
        mode.played += 1
        if guessCount > 0 {
            mode.won += 1
            mode.totalGuesses += guessCount
        }
        if let time = solveTime, guessCount > 0 {
            mode.totalTime += time
            mode.timedWins += 1
        }
        stats.modes[game.rawValue] = mode

        // Best times
        if let time = solveTime, guessCount > 0 {
            let existing = stats.bestTimes[game.rawValue] ?? Int.max
            if time < existing {
                stats.bestTimes[game.rawValue] = time
                if existing != Int.max {
                    // Beat a previous record — celebrate!
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        HapticManager.success()
                        self.showToast("Personal best! \(time / 60):\(String(format: "%02d", time % 60))")
                    }
                }
            }
        }

        // Calendar heatmap
        let dateKey = calendarDateKey(for: dayIndex)
        var day = stats.calendar[dateKey] ?? DayResult()
        day.played += 1
        if guessCount > 0 { day.won += 1 }
        stats.calendar[dateKey] = day

        // Per-day per-game result (for forgiven puzzle system)
        var dayResults = stats.dayGameResults[dateKey] ?? [:]
        dayResults[game.rawValue] = guessCount
        stats.dayGameResults[dateKey] = dayResults
    }

    private static let dateKeyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "UTC")!
        return f
    }()

    func calendarDateKey(for index: Int) -> String {
        let totalSeconds = GameState.epoch.timeIntervalSince1970 + Double(index) * 86400
        let date = Date(timeIntervalSince1970: totalSeconds)
        return GameState.dateKeyFormatter.string(from: date)
    }

    // MARK: - Dev mode (7 taps on settings gear)
    func handleSettingsGearTap() {
        let now = Date()
        if let last = devTapTimer, now.timeIntervalSince(last) > 3 {
            devTapCount = 0
        }
        devTapTimer = now
        devTapCount += 1
        if devTapCount >= 7 {
            devMode.toggle()
            devTapCount = 0
            showToast(devMode ? "Dev mode ON" : "Dev mode OFF")
            if !devMode {
                debugDayOffset = 0
            }
        }
    }

    // MARK: - New day detection
    private var lastKnownDayIndex: Int = -1

    func checkForNewDay() {
        // Don't reset during archive mode
        guard !isArchiveMode else { return }
        if lastKnownDayIndex == -1 {
            lastKnownDayIndex = dayIndex
            return
        }
        if dayIndex != lastKnownDayIndex {
            lastKnownDayIndex = dayIndex
            // Cancel any running timer before resetting state
            timerCancellable?.cancel()
            timerRunning = false
            // Reset for new day
            done = [:]
            results = [:]
            currentInput = ""
            todaySolveTimes = [:]
            activeGame = todaysGames.first ?? .clue
            load()
            showToast("New day! Refreshing...")
        }
    }

    // MARK: - Forgiven Puzzles
    // When a bad puzzle is confirmed post-launch, add it here in the next app update.
    // Players who lost on these puzzles get their stats auto-corrected.
    func applyForgivenPuzzles() {
        let processedKey = "qx_forgiven_applied"
        var processed = Set(UserDefaults.standard.stringArray(forKey: processedKey) ?? [])
        var adjusted = false

        for fp in PuzzleIntegrity.forgivenPuzzles {
            let key = "\(fp.game)_\(fp.dayIndex)"
            guard !processed.contains(key) else { continue }

            let dateKey = calendarDateKey(for: fp.dayIndex)

            // Check if this specific game was played as a loss on that day
            if let dayResults = stats.dayGameResults[dateKey],
               let guessResult = dayResults[fp.game],
               guessResult == 0 {
                // Remove the loss from aggregate stats
                stats.played = max(0, stats.played - 1)
                stats.dist["X"] = max(0, (stats.dist["X"] ?? 0) - 1)

                if var mode = stats.modes[fp.game] {
                    mode.played = max(0, mode.played - 1)
                    stats.modes[fp.game] = mode
                }

                // Fix calendar day
                if var day = stats.calendar[dateKey] {
                    day.played = max(0, day.played - 1)
                    stats.calendar[dateKey] = day
                }

                // Mark as forgiven in day results
                stats.dayGameResults[dateKey]?[fp.game] = -1

                adjusted = true
            }

            processed.insert(key)
        }

        if adjusted {
            UserDefaults.standard.set(Array(processed), forKey: processedKey)
            save()
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.showToast("Stats adjusted for a puzzle correction")
            }
        } else if processed.count > (UserDefaults.standard.stringArray(forKey: processedKey)?.count ?? 0) {
            UserDefaults.standard.set(Array(processed), forKey: processedKey)
        }
    }

    // MARK: - Accent Color
    func updateCustomAccent() {
        if accentColor.isEmpty {
            GameColors._customAccent = nil
        } else if accentColor.hasPrefix("#"), accentColor.count == 7 {
            let hex = String(accentColor.dropFirst())
            GameColors._customAccent = Color(hex: hex)
        } else {
            GameColors._customAccent = nil
        }
    }

    // MARK: - Title screen
    func dismissTitleScreen() {
        showTitleScreen = false
        UserDefaults.standard.set(true, forKey: "qx_seen_splash")
    }

    // MARK: - Timer
    func startGameTimer(_ game: GameType) {
        gameStartTimes[game.rawValue] = Date()
        guard qwixenPlus else { return }
        timerSeconds = 0
        timerRunning = true
        timerCancellable?.cancel()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if let start = self.gameStartTimes[self.activeGame.rawValue] {
                    self.timerSeconds = Int(Date().timeIntervalSince(start))
                }
            }
    }

    func stopGameTimer(_ game: GameType) {
        if activeGame == game {
            timerRunning = false
            timerCancellable?.cancel()
        }
    }

    var formattedTime: String {
        let m = timerSeconds / 60
        let s = timerSeconds % 60
        return "\(m):\(String(format: "%02d", s))"
    }

    // MARK: - Date string (matches puzzle day, not local time)
    private static let displayDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        f.timeZone = TimeZone(identifier: "UTC")!
        return f
    }()

    var dateString: String {
        let totalSeconds = GameState.epoch.timeIntervalSince1970 + Double(dayIndex) * 86400
        let date = Date(timeIntervalSince1970: totalSeconds)
        return GameState.displayDateFormatter.string(from: date)
    }

    // MARK: - Submit guess (via Notification)
    func submitGuess() {
        let input = currentInput.trimmingCharacters(in: .whitespaces)
        guard !input.isEmpty else { return }
        NotificationCenter.default.post(
            name: .qwixenSubmitGuess,
            object: nil,
            userInfo: ["input": input]
        )
        currentInput = ""
    }

    // MARK: - Toast
    func showToast(_ message: String, duration: TimeInterval = 2.0) {
        toastMessage = message
        toastTimer?.cancel()
        toastTimer = Just(())
            .delay(for: .seconds(duration), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                withAnimation { self?.toastMessage = nil }
            }
    }

    // MARK: - Share text
    func shareText() -> String {
        let games = todaysGames
        let emojis = games.map { game -> String in
            guard done[game.rawValue] == true else { return "\u{2B1C}" }
            let r = results[game.rawValue] ?? 0
            if r == 0 { return "\u{1F7E5}" }
            if r == 1 { return "\u{1F7E9}" }
            if r <= 3 { return "\u{1F7E8}" }
            return "\u{1F7E7}"
        }.joined()

        let plusLabel = qwixenPlus ? "+" : ""
        var text = "QWIXEN\(plusLabel)\(difficulty.shareLabel) \u{00B7} \(dateString)"

        // Add total time for QWIXEN+ users
        if qwixenPlus {
            let total = games.compactMap { todaySolveTimes[$0.rawValue] }.reduce(0, +)
            if total > 0 {
                let m = total / 60
                let s = total % 60
                text += " \u{00B7} \(m):\(String(format: "%02d", s))"
            }
        }

        text += "\n\(emojis)\nQWIXEN"
        return text
    }

    // MARK: - Puzzle index helpers
    /// Standard puzzle index: dayIndex % array.count
    func puzzleIndex(for array: [Any]) -> Int {
        guard !array.isEmpty else { return 0 }
        return dayIndex % array.count
    }

    /// Rotating puzzle index: count only days where game appeared, then use (count-1) % array.count
    /// O(1) calculation — FLIP appears 4 days/week (Sun/Mon/Wed/Fri), PRISM 3 days/week (Tue/Thu/Sat)
    func rotatingIndex(for gameId: String, arrayCount: Int) -> Int {
        guard arrayCount > 0, dayIndex >= 0 else { return 0 }
        // Each 7-day week has exactly 4 FLIP days and 3 PRISM days
        let fullWeeks = dayIndex / 7
        let remainderDays = dayIndex % 7

        // Epoch is March 24, 2026 = Tuesday (jsDow=2)
        // Day offsets within a week from epoch: Tue(0), Wed(1), Thu(2), Fri(3), Sat(4), Sun(5), Mon(6)
        // FLIP days in a week from epoch: Wed(1), Fri(3), Sun(5), Mon(6) = 4 days
        // PRISM days in a week from epoch: Tue(0), Thu(2), Sat(4) = 3 days
        let flipDaysPerWeek = 4
        let prismDaysPerWeek = 3

        // Cumulative counts within a week starting from epoch (Wednesday)
        // Day 0=Wed(F), 1=Thu(P), 2=Fri(F), 3=Sat(P), 4=Sun(F), 5=Mon(F), 6=Tue(P)
        // FLIP cumulative:  [1, 1, 2, 2, 3, 4, 4]
        // PRISM cumulative: [0, 1, 1, 2, 2, 2, 3]
        let flipRemainderCounts = [1, 1, 2, 2, 3, 4, 4]
        let prismRemainderCounts = [0, 1, 1, 2, 2, 2, 3]

        let count: Int
        if gameId == "flip" {
            count = fullWeeks * flipDaysPerWeek + flipRemainderCounts[remainderDays]
        } else {
            count = fullWeeks * prismDaysPerWeek + prismRemainderCounts[remainderDays]
        }
        return max(0, count - 1) % arrayCount
    }

    /// Seeded shuffle for Grid
    func seededShuffle<T>(_ array: [T]) -> [T] {
        var arr = array
        var seed: UInt64 = UInt64(dayIndex) &* 2654435761
        func rng() -> Double {
            seed = (seed &+ 0x6D2B79F5)
            var t = seed ^ (seed >> 15)
            t = t &* (1 | seed)
            t = (t &+ (t ^ (t >> 7)) &* (61 | t)) ^ t
            return Double((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
        }
        for i in stride(from: arr.count - 1, through: 1, by: -1) {
            let j = Int(rng() * Double(i + 1))
            arr.swapAt(i, j)
        }
        return arr
    }
}

// MARK: - Notification
extension Notification.Name {
    static let qwixenSubmitGuess = Notification.Name("qwixenSubmitGuess")
}

// MARK: - Stats model
struct QWIXENStats: Codable {
    var played: Int = 0
    var won: Int = 0
    var streak: Int = 0
    var maxStreak: Int = 0
    var dist: [String: Int] = ["1": 0, "2": 0, "3": 0, "4": 0, "5": 0, "X": 0]

    // Per-game stats (QWIXEN+ detailed stats)
    var modes: [String: GameModeStats] = [:]
    // Calendar heatmap: "YYYY-MM-DD" -> DayResult
    var calendar: [String: DayResult] = [:]
    // Best solve times per game (seconds)
    var bestTimes: [String: Int] = [:]
    // Per-day per-game results: dateKey -> [gameType: guessCount] (0 = loss, -1 = forgiven)
    var dayGameResults: [String: [String: Int]] = [:]

    var winPercent: Int {
        played > 0 ? Int(round(Double(won) / Double(played) * 100)) : 0
    }
}

struct GameModeStats: Codable {
    var played: Int = 0
    var won: Int = 0
    var totalGuesses: Int = 0
    var totalTime: Int = 0
    var timedWins: Int = 0

    var winPercent: Int {
        played > 0 ? Int(round(Double(won) / Double(played) * 100)) : 0
    }

    var avgGuesses: Double {
        won > 0 ? Double(totalGuesses) / Double(won) : 0
    }

    var avgTime: Int {
        timedWins > 0 ? totalTime / timedWins : 0
    }
}

struct DayResult: Codable {
    var played: Int = 0
    var won: Int = 0
}

// MARK: - Weekly Challenge
struct WeeklyChallengeResult: Codable {
    var won: Bool = false
    var time: Int = 0 // seconds
    var guesses: Int = 0
}

struct WeeklyChallengeStats: Codable {
    var results: [String: WeeklyChallengeResult] = [:] // "w0", "w1", etc.
    var bestTime: Int = 0
}

// MARK: - Puzzle Integrity
struct ForgivenPuzzle {
    let game: String
    let dayIndex: Int
}

enum PuzzleIntegrity {
    // Add confirmed bad puzzles here in each app update.
    // Format: ForgivenPuzzle(game: "clue", dayIndex: 42)
    // dayIndex is days since epoch (March 24, 2026 UTC).
    // Players who lost on these puzzles will have the loss removed from their stats.
    static let forgivenPuzzles: [ForgivenPuzzle] = [
        // No known issues at launch
    ]
}

// MARK: - Color(hex:)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
