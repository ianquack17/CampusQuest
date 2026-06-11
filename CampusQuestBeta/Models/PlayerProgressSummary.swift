import Foundation

/// Local-only player progression for the MVP. XP currently mirrors earned quest points,
/// which keeps leveling easy to reason about until profiles/accounts exist.
struct PlayerProgressSummary: Equatable {
    static let xpPerLevel = 500

    let totalXP: Int

    var level: Int {
        (totalXP / Self.xpPerLevel) + 1
    }

    var currentLevelXP: Int {
        totalXP % Self.xpPerLevel
    }

    var xpToNextLevel: Int {
        Self.xpPerLevel - currentLevelXP
    }

    var progressToNextLevel: Double {
        Double(currentLevelXP) / Double(Self.xpPerLevel)
    }

    var xpProgressText: String {
        "\(currentLevelXP) / \(Self.xpPerLevel) XP"
    }
}
