import Foundation

struct ExplorationProgressSummary: Equatable {
    let discoveredTiles: Int
    let totalTiles: Int
    let totalXP: Int

    var remainingTiles: Int {
        max(totalTiles - discoveredTiles, 0)
    }

    var completionPercentage: Double {
        guard totalTiles > 0 else { return 0 }
        return Double(discoveredTiles) / Double(totalTiles)
    }

    var percentageText: String {
        "\(Int((completionPercentage * 100).rounded()))%"
    }
}

struct DistrictExplorationProgress: Identifiable, Equatable {
    let district: District
    let discoveredTiles: Int
    let totalTiles: Int

    var id: District.ID { district.id }

    var completionPercentage: Double {
        guard totalTiles > 0 else { return 0 }
        return Double(discoveredTiles) / Double(totalTiles)
    }

    var percentageText: String {
        "\(Int((completionPercentage * 100).rounded()))%"
    }
}
