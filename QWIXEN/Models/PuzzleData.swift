import Foundation

// MARK: - CLUE (twin)
struct CluePuzzle: Codable {
    let w: String
    let c1: String
    let c2: String
    let c3: String?
    let c4: String?

    var allClues: [String] {
        var clues = [c1, c2]
        if let c3 = c3 { clues.append(c3) }
        if let c4 = c4 { clues.append(c4) }
        return clues
    }
}

// MARK: - BOND: Morph type
struct MorphPuzzle: Codable {
    let e: String      // answer
    let p: String      // "pre" or "suf"
    let w: [String]
}

// MARK: - BOND: Nexus type
struct NexusPuzzle: Codable {
    let n: String      // answer
    let t: Int         // 1=before, 2=after, 4=mixed
    let w: [String]
    let bw: [String]?  // "before" words (mixed type)
    let aw: [String]?  // "after" words (mixed type)
}

// MARK: - GRID
struct GridGroup: Codable, Equatable {
    let l: String
    let w: [String]
}

struct GridPuzzle: Codable {
    let d: Int
    let g: [GridGroup]
}

// MARK: - FLIP
struct FlipPuzzle: Codable {
    let w: String
    let d1: String
    let d2: String
}

// MARK: - PRISM
struct PrismPuzzle: Codable {
    let a: String
    let c: [String]
}

// MARK: - LINK
struct LinkPuzzle: Codable {
    let a: String
    let b: String
    let ans: String
    let alt: [String]?
}

// MARK: - GHOST
struct GhostPuzzle: Codable {
    let answer: String
    let clues: [String]  // 4 clues, ordered hardest → easiest
}

// MARK: - FAUX
struct FauxPuzzle: Codable {
    let sentence: String
    let wrongWord: String
    let correctWord: String
    let hasError: Bool
}

// MARK: - Loader (with cache — prevents re-parsing JSON on every SwiftUI view rebuild)
enum PuzzleLoader {
    private static var cache: [String: Any] = [:]

    static func load<T: Decodable>(_ name: String) -> [T] {
        if let cached = cache[name] as? [T] {
            return cached
        }
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else {
            #if DEBUG
            print("PuzzleLoader: \(name).json not found")
            #endif
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let result = try JSONDecoder().decode([T].self, from: data)
            cache[name] = result
            return result
        } catch {
            #if DEBUG
            print("PuzzleLoader: decode error \(name).json — \(error)")
            #endif
            return []
        }
    }
}
