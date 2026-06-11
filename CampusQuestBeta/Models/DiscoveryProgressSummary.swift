import Foundation

struct DiscoveryProgressSummary: Equatable {
    let unlocked: Int
    let total: Int
    let totalXP: Int

    var remaining: Int { max(total - unlocked, 0) }

    var completionPercentage: Double {
        guard total > 0 else { return 0 }
        return Double(unlocked) / Double(total)
    }

    var percentageText: String {
        "\(Int((completionPercentage * 100).rounded()))%"
    }
}
