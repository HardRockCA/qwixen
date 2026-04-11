import UIKit

/// Centralized haptic feedback manager for QWIXEN
enum HapticManager {
    
    // MARK: - Haptic Generators
    private static let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    private static let selectionGenerator = UISelectionFeedbackGenerator()
    
    // MARK: - Public API
    
    /// Light tap - for button taps, selections
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    /// Medium tap - for confirmations, submissions
    static func medium() {
        impactGenerator.impactOccurred()
    }
    
    /// Heavy tap - for major actions, game completion
    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
    
    /// Selection changed - for tab switching, word selection
    static func selection() {
        selectionGenerator.selectionChanged()
    }
    
    /// Success - for correct guesses, puzzle completion
    static func success() {
        notificationGenerator.notificationOccurred(.success)
    }
    
    /// Warning - for one-away feedback, hints
    static func warning() {
        notificationGenerator.notificationOccurred(.warning)
    }
    
    /// Error - for wrong guesses, game over
    static func error() {
        notificationGenerator.notificationOccurred(.error)
    }
    
    /// Prepare generators for immediate use (call before expected haptic)
    static func prepare() {
        impactGenerator.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }
}

