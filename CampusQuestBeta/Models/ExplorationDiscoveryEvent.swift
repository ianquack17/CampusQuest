import Foundation

struct ExplorationDiscoveryEvent: Identifiable, Equatable {
    let id = UUID()
    let tile: ExplorationTile
    let districtName: String
    let xpEarned: Int
    let updatedPercentageText: String
    let districtCompleted: Bool
}
