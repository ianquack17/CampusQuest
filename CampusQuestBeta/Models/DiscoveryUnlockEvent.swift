import Foundation

struct DiscoveryUnlockEvent: Identifiable, Equatable {
    let id = UUID()
    let discovery: Discovery
    let updatedTotalXP: Int
}
