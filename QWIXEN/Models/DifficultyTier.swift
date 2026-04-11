import Foundation

enum DifficultyTier: String, Codable, CaseIterable {
    case casual
    case challenge
    case extreme

    var label: String {
        switch self {
        case .casual:    return "CASUAL"
        case .challenge: return "CHALLENGE"
        case .extreme:   return "EXTREME"
        }
    }

    var maxGuesses: Int {
        switch self {
        case .casual:    return 5
        case .challenge: return 4
        case .extreme:   return 3
        }
    }

    var descriptionText: String {
        switch self {
        case .casual:    return "5 guesses \u{00B7} Full hints"
        case .challenge: return "4 guesses \u{00B7} Fewer hints"
        case .extreme:   return "3 guesses \u{00B7} No hints"
        }
    }

    var shareLabel: String {
        switch self {
        case .casual:    return ""
        case .challenge: return " CHALLENGE"
        case .extreme:   return " EXTREME"
        }
    }

    var requiresPlus: Bool { self == .extreme }

    // MARK: - Hint tiles
    var showHintTiles: Bool { self != .extreme }

    /// Returns hint reveal order: outside-in (left, right, left+1, right-1, ...)
    static func hintOrder(for length: Int) -> [Int] {
        var order: [Int] = []
        var l = 0, r = length - 1
        while l <= r {
            order.append(l)
            if l != r { order.append(r) }
            l += 1; r -= 1
        }
        return order
    }

    /// Whether to reveal a hint letter after this many total guesses
    func shouldRevealHintLetter(answerLength: Int, guessCount: Int) -> Bool {
        guard self == .casual else { return false }
        if answerLength <= 3 {
            return guessCount == 3
        } else {
            return guessCount == 2 || guessCount == 4
        }
    }

    // MARK: - Progressive reveals (clues / bond words)
    /// Guess numbers at which a hidden clue/word is revealed
    func progressiveRevealGuesses() -> [Int] {
        switch self {
        case .casual:    return [2, 4]
        case .challenge: return [2]
        case .extreme:   return []
        }
    }

    /// How many clues/words are visible from the start
    var initialVisibleCount: Int {
        switch self {
        case .extreme: return 999 // all visible
        default:       return 3   // first 3 for clue (2 clues shown), first 3 for bond
        }
    }

    // MARK: - GRID difficulty
    func gridDifficulty(dayOfWeek dow: Int) -> Int {
        // dow: 0=Sun, 1=Mon, ..., 6=Sat (UTC)
        switch self {
        case .casual:
            if dow >= 1 && dow <= 2 { return 1 }       // Mon/Tue easy
            else if dow >= 3 && dow <= 4 { return 2 }   // Wed/Thu medium
            else { return 3 }                            // Fri/Sat/Sun hard
        case .challenge:
            if dow >= 5 || dow == 0 { return 3 }        // Fri-Sun hard
            else { return 2 }                            // Mon-Thu medium
        case .extreme:
            return 3                                     // always hard
        }
    }

    var showOneAway: Bool { self != .extreme }
}
