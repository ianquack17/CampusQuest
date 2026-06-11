import Foundation

/// Snapshot of overall quest progress for HUDs, journals, and future profile systems.
struct QuestProgressSummary: Equatable {
    let completed: Int
    let total: Int
    let totalScore: Int

    var remaining: Int {
        max(total - completed, 0)
    }

    var completionPercentage: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }

    var percentageText: String {
        "\(Int((completionPercentage * 100).rounded()))%"
    }
}
