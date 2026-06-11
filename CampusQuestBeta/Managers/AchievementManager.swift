import Foundation

/// Placeholder achievement framework. It currently tracks exploration milestones only,
/// but the shape is ready for quests, teams, events, and collectibles later.
final class AchievementManager: ObservableObject {
    @Published private(set) var achievements: [Achievement]
    @Published private(set) var unlockedAchievementIDs: Set<Achievement.ID>

    private let unlockedAchievementIDsKey = "unlockedAchievementIDs"
    private let userDefaults: UserDefaults

    init(achievements: [Achievement] = Achievement.explorationAchievements, userDefaults: UserDefaults = .standard) {
        self.achievements = achievements
        self.userDefaults = userDefaults
        self.unlockedAchievementIDs = Set(userDefaults.stringArray(forKey: unlockedAchievementIDsKey) ?? [])
    }

    func isUnlocked(_ achievement: Achievement) -> Bool {
        unlockedAchievementIDs.contains(achievement.id)
    }

    @discardableResult
    func updateExplorationAchievements(progress: Double) -> [Achievement] {
        let newlyUnlocked = achievements.filter { achievement in
            progress >= achievement.threshold && !unlockedAchievementIDs.contains(achievement.id)
        }
        guard !newlyUnlocked.isEmpty else { return [] }
        for achievement in newlyUnlocked {
            unlockedAchievementIDs.insert(achievement.id)
        }
        userDefaults.set(Array(unlockedAchievementIDs), forKey: unlockedAchievementIDsKey)
        return newlyUnlocked
    }

    func resetProgress() {
        unlockedAchievementIDs = []
        userDefaults.removeObject(forKey: unlockedAchievementIDsKey)
    }
}
