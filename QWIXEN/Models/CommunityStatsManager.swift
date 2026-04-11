import CloudKit

/// Manages anonymous community puzzle stats via CloudKit.
/// Each record stores: game type, day index, guess count (0 = loss).
/// Fetched stats tell the player how they compare to everyone else.
class CommunityStatsManager {
    static let shared = CommunityStatsManager()

    private let container = CKContainer(identifier: "iCloud.Cloud.com.christopherliebe.qwixen")
    private var db: CKDatabase { container.publicCloudDatabase }

    // Cache fetched stats per day+game to avoid repeated queries
    private var cache: [String: CommunityResult] = [:]

    // MARK: - Submit result after completing a puzzle
    func submitResult(game: String, dayIndex: Int, guesses: Int) {
        let record = CKRecord(recordType: "PuzzleResult")
        record["game"] = game as CKRecordValue
        record["dayIndex"] = dayIndex as CKRecordValue
        record["guesses"] = guesses as CKRecordValue

        db.save(record) { _, error in
            #if DEBUG
            if let error = error {
                print("CommunityStats: submit failed — \(error.localizedDescription)")
            }
            #endif
        }
    }

    // MARK: - Fetch community stats for a specific puzzle
    func fetchStats(game: String, dayIndex: Int, playerGuesses: Int, completion: @escaping (String?) -> Void) {
        let key = "\(game)_\(dayIndex)"

        // Return cached result if available
        if let cached = cache[key] {
            completion(formatResult(cached, playerGuesses: playerGuesses, game: game))
            return
        }

        let predicate = NSPredicate(format: "game == %@ AND dayIndex == %d", game, dayIndex)
        let query = CKQuery(recordType: "PuzzleResult", predicate: predicate)

        db.fetch(withQuery: query, inZoneWith: nil, desiredKeys: ["guesses"], resultsLimit: 5000) { result in
            switch result {
            case .success(let (matchResults, _)):
                var totalPlayers = 0
                var totalWins = 0
                var guessDist: [Int: Int] = [:] // guesses -> count

                for (_, recordResult) in matchResults {
                    if case .success(let record) = recordResult {
                        let g = record["guesses"] as? Int ?? 0
                        totalPlayers += 1
                        if g > 0 { totalWins += 1 }
                        guessDist[g, default: 0] += 1
                    }
                }

                let communityResult = CommunityResult(
                    totalPlayers: totalPlayers,
                    totalWins: totalWins,
                    guessDist: guessDist
                )
                self.cache[key] = communityResult

                DispatchQueue.main.async {
                    completion(self.formatResult(communityResult, playerGuesses: playerGuesses, game: game))
                }

            case .failure(let error):
                #if DEBUG
                print("CommunityStats: fetch failed — \(error.localizedDescription)")
                #endif
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }

    // MARK: - Format the community comparison string
    private func formatResult(_ result: CommunityResult, playerGuesses: Int, game: String) -> String? {
        guard result.totalPlayers >= 5 else { return nil } // Need enough data

        if playerGuesses == 0 {
            // Player lost
            let othersLost = result.guessDist[0, default: 0]
            let lossPercent = Int(round(Double(othersLost) / Double(result.totalPlayers) * 100))
            if lossPercent > 50 {
                return "\(lossPercent)% of players also missed this one"
            } else {
                return "A tough one — \(lossPercent)% of players also missed it"
            }
        } else {
            // Player won — what percent did same or worse?
            var sameOrWorse = 0
            for (guesses, count) in result.guessDist {
                if guesses == 0 || guesses >= playerGuesses {
                    sameOrWorse += count
                }
            }
            let betterThanPercent = Int(round(Double(sameOrWorse) / Double(result.totalPlayers) * 100))
            return "Better than \(betterThanPercent)% of players"
        }
    }
}

struct CommunityResult {
    let totalPlayers: Int
    let totalWins: Int
    let guessDist: [Int: Int]
}
