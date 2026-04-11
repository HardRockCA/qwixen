import SwiftUI

/// Typography system that supports Dynamic Type
enum QWIXENTypography {
    
    // MARK: - Display & Headers
    
    /// Large game titles - supports Dynamic Type
    static func gameTitle() -> Font {
        .system(size: 18, weight: .heavy, design: .default)
    }
    
    /// Section headers
    static func header() -> Font {
        .system(size: 15, weight: .semibold, design: .default)
    }
    
    // MARK: - Body Text
    
    /// Standard body text - supports Dynamic Type
    static func body() -> Font {
        .system(size: 15, weight: .medium, design: .default)
    }
    
    /// Secondary body text
    static func bodySecondary() -> Font {
        .system(size: 13, weight: .medium, design: .default)
    }
    
    // MARK: - Game-Specific
    
    /// Large puzzle text (clue words, grid words, etc.)
    static func puzzleText() -> Font {
        .system(size: 16, weight: .bold, design: .monospaced)
    }
    
    /// Small puzzle labels
    static func puzzleLabel() -> Font {
        .system(size: 14, weight: .bold, design: .monospaced)
    }
    
    /// Hint tiles
    static func hintTile() -> Font {
        .system(size: 18, weight: .heavy, design: .monospaced)
    }
    
    // MARK: - UI Elements
    
    /// Tab bar labels
    static func tabLabel() -> Font {
        .system(size: 13, weight: .heavy, design: .default)
    }
    
    /// Button text
    static func button() -> Font {
        .system(size: 15, weight: .heavy, design: .default)
    }
    
    /// Badge text
    static func badge() -> Font {
        .system(size: 12, weight: .heavy, design: .default)
    }
    
    /// Small badge or pill
    static func smallBadge() -> Font {
        .system(size: 12, weight: .heavy, design: .monospaced)
    }
    
    /// Caption text
    static func caption() -> Font {
        .system(size: 13, weight: .semibold, design: .default)
    }
    
    // MARK: - Input
    
    /// Text field input
    static func input() -> Font {
        .system(size: 20, weight: .bold, design: .monospaced)
    }
    
    /// Guess history
    static func guess() -> Font {
        .system(size: 13, weight: .bold, design: .monospaced)
    }
}

// MARK: - Dynamic Type Scale Modifier
struct DynamicTypeScaleModifier: ViewModifier {
    @Environment(\.sizeCategory) var sizeCategory
    
    let baseFont: Font
    let maxScale: CGFloat
    
    func body(content: Content) -> some View {
        content
            .font(baseFont)
            .dynamicTypeSize(...(maxScale > 1.5 ? .accessibility3 : .xxxLarge))
    }
}

extension View {
    /// Limits Dynamic Type scaling to prevent layout breaking
    /// - Parameters:
    ///   - font: Base font to use
    ///   - maxScale: Maximum scale factor (1.0 = no scaling, 2.0 = 2x)
    func scaledFont(_ font: Font, maxScale: CGFloat = 1.5) -> some View {
        modifier(DynamicTypeScaleModifier(baseFont: font, maxScale: maxScale))
    }
}
