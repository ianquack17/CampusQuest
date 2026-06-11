import SwiftUI

/// Centralizes the playful visual language so future features can reuse the same game UI tone.
enum GameTheme {
    static let lakerBlue = Color(red: 0.02, green: 0.18, blue: 0.52)
    static let lakerGold = Color(red: 1.0, green: 0.78, blue: 0.18)
    static let questBlue = Color(red: 0.13, green: 0.44, blue: 1.0)
    static let questGreen = Color(red: 0.14, green: 0.72, blue: 0.34)
    static let questOrange = Color(red: 1.0, green: 0.45, blue: 0.15)
    static let ink = Color(red: 0.06, green: 0.08, blue: 0.16)
    static let card = Color.white.opacity(0.94)

    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [lakerBlue, Color(red: 0.0, green: 0.38, blue: 0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var rewardGradient: LinearGradient {
        LinearGradient(
            colors: [lakerGold, Color(red: 1.0, green: 0.52, blue: 0.14)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
