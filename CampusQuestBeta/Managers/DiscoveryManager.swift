import CoreLocation
import Foundation

/// Owns passive collectible unlocks. This stays separate from QuestManager so objectives
/// and exploration rewards can evolve independently for badges, events, teams, and campus competitions.
final class DiscoveryManager: ObservableObject {
    @Published private(set) var discoveries: [Discovery]
    @Published private(set) var unlockedDiscoveryIDs: Set<Discovery.ID>

    private let unlockedDiscoveryIDsKey = "unlockedDiscoveryIDs"
    private let userDefaults: UserDefaults

    var totalXP: Int {
        discoveries
            .filter { unlockedDiscoveryIDs.contains($0.id) }
            .reduce(0) { $0 + $1.xpReward }
    }

    var progressSummary: DiscoveryProgressSummary {
        DiscoveryProgressSummary(unlocked: unlockedDiscoveryIDs.count, total: discoveries.count, totalXP: totalXP)
    }

    init(discoveries: [Discovery] = Discovery.sampleDiscoveries, userDefaults: UserDefaults = .standard) {
        self.discoveries = discoveries
        self.userDefaults = userDefaults
        self.unlockedDiscoveryIDs = Self.loadDiscoveryIDs(from: userDefaults, key: unlockedDiscoveryIDsKey)
    }

    func distance(from playerLocation: CLLocation?, to discovery: Discovery) -> CLLocationDistance? {
        guard let playerLocation else { return nil }
        return playerLocation.distance(from: discovery.location)
    }

    func isUnlocked(_ discovery: Discovery) -> Bool {
        unlockedDiscoveryIDs.contains(discovery.id)
    }

    func unlockNearbyDiscoveries(playerLocation: CLLocation?) -> [Discovery] {
        guard let playerLocation else { return [] }

        let newlyUnlocked = discoveries.filter { discovery in
            !isUnlocked(discovery) && playerLocation.distance(from: discovery.location) <= discovery.discoveryRadius
        }

        guard !newlyUnlocked.isEmpty else { return [] }
        for discovery in newlyUnlocked {
            unlockedDiscoveryIDs.insert(discovery.id)
        }
        persistUnlockedDiscoveryIDs()
        return newlyUnlocked
    }

    func resetProgress() {
        unlockedDiscoveryIDs = []
        userDefaults.removeObject(forKey: unlockedDiscoveryIDsKey)
    }

    private func persistUnlockedDiscoveryIDs() {
        let ids = unlockedDiscoveryIDs.map(\.uuidString)
        userDefaults.set(ids, forKey: unlockedDiscoveryIDsKey)
    }

    private static func loadDiscoveryIDs(from userDefaults: UserDefaults, key: String) -> Set<Discovery.ID> {
        let savedIDs = userDefaults.stringArray(forKey: key) ?? []
        return Set(savedIDs.compactMap(UUID.init(uuidString:)))
    }
}
