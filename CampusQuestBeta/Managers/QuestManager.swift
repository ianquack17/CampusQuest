import CoreLocation
import Foundation

/// Owns quest progress, discovery, scoring, and local persistence. This is deliberately
/// isolated from SwiftUI so future systems such as accounts, teams, achievements, or a
/// backend quest feed can replace storage without rewriting map/journal views.
final class QuestManager: ObservableObject {
    @Published private(set) var quests: [Quest]
    @Published private(set) var completedQuestIDs: Set<Quest.ID>
    @Published private(set) var discoveredQuestIDs: Set<Quest.ID>

    private let completedQuestIDsKey = "completedQuestIDs"
    private let discoveredQuestIDsKey = "discoveredQuestIDs"
    private let userDefaults: UserDefaults

    var totalPoints: Int {
        quests
            .filter { completedQuestIDs.contains($0.id) }
            .reduce(0) { $0 + $1.points }
    }

    var progressSummary: QuestProgressSummary {
        QuestProgressSummary(
            completed: completedQuestIDs.count,
            total: quests.count,
            totalScore: totalPoints
        )
    }

    init(quests: [Quest] = Quest.sampleQuests, userDefaults: UserDefaults = .standard) {
        self.quests = quests
        self.userDefaults = userDefaults
        self.completedQuestIDs = Self.loadQuestIDs(from: userDefaults, key: completedQuestIDsKey)
        self.discoveredQuestIDs = Self.loadQuestIDs(from: userDefaults, key: discoveredQuestIDsKey)
    }

    func distance(from playerLocation: CLLocation?, to quest: Quest) -> CLLocationDistance? {
        guard let playerLocation else { return nil }
        return playerLocation.distance(from: quest.location)
    }

    func canComplete(_ quest: Quest, playerLocation: CLLocation?) -> Bool {
        guard !isCompleted(quest), let distance = distance(from: playerLocation, to: quest) else {
            return false
        }

        return distance <= quest.completionRadius
    }

    @discardableResult
    func complete(_ quest: Quest, playerLocation: CLLocation?) -> Bool {
        guard canComplete(quest, playerLocation: playerLocation) else { return false }
        completedQuestIDs.insert(quest.id)
        discoveredQuestIDs.insert(quest.id)
        persistCompletedQuestIDs()
        persistDiscoveredQuestIDs()
        return true
    }

    func isCompleted(_ quest: Quest) -> Bool {
        completedQuestIDs.contains(quest.id)
    }

    func isDiscovered(_ quest: Quest) -> Bool {
        discoveredQuestIDs.contains(quest.id) || isCompleted(quest)
    }

    func discover(_ quest: Quest) {
        guard !discoveredQuestIDs.contains(quest.id) else { return }
        discoveredQuestIDs.insert(quest.id)
        persistDiscoveredQuestIDs()
    }

    func discoverNearbyQuests(playerLocation: CLLocation?, discoveryRadius: CLLocationDistance = 140) {
        guard let playerLocation else { return }

        for quest in quests where !isDiscovered(quest) {
            if playerLocation.distance(from: quest.location) <= discoveryRadius {
                discoveredQuestIDs.insert(quest.id)
            }
        }

        persistDiscoveredQuestIDs()
    }

    func resetProgress() {
        completedQuestIDs = []
        discoveredQuestIDs = []
        userDefaults.removeObject(forKey: completedQuestIDsKey)
        userDefaults.removeObject(forKey: discoveredQuestIDsKey)
    }

    private func persistCompletedQuestIDs() {
        let ids = completedQuestIDs.map(\.uuidString)
        userDefaults.set(ids, forKey: completedQuestIDsKey)
    }

    private func persistDiscoveredQuestIDs() {
        let ids = discoveredQuestIDs.map(\.uuidString)
        userDefaults.set(ids, forKey: discoveredQuestIDsKey)
    }

    private static func loadQuestIDs(from userDefaults: UserDefaults, key: String) -> Set<Quest.ID> {
        let savedIDs = userDefaults.stringArray(forKey: key) ?? []
        return Set(savedIDs.compactMap(UUID.init(uuidString:)))
    }
}
