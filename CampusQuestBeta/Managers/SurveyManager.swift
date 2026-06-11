import CoreLocation
import Foundation

struct SurveyState: Equatable {
    let canSurvey: Bool
    let cooldownRemaining: TimeInterval
    let isInRange: Bool
}

/// Handles repeatable location interactions for already-unlocked discoveries.
/// Surveys are intentionally local for now and use a fixed 12-hour cooldown.
final class SurveyManager: ObservableObject {
    @Published private(set) var lastSurveyDatesByDiscoveryID: [Discovery.ID: Date]
    @Published private(set) var totalSurveyXP: Int

    let cooldownDuration: TimeInterval = 12 * 60 * 60
    let interactionRadius: CLLocationDistance = 55
    let surveyXPReward = 10

    private let lastSurveyDatesKey = "lastSurveyDatesByDiscoveryID"
    private let totalSurveyXPKey = "totalSurveyXP"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.lastSurveyDatesByDiscoveryID = Self.loadSurveyDates(from: userDefaults, key: lastSurveyDatesKey)
        self.totalSurveyXP = userDefaults.integer(forKey: totalSurveyXPKey)
    }

    func tokenReward(for discovery: Discovery) -> Int {
        switch discovery.rarity {
        case .common: return 5
        case .rare: return 10
        case .epic: return 18
        case .legendary: return 30
        }
    }

    func state(for discovery: Discovery, playerLocation: CLLocation?, isUnlocked: Bool, now: Date = Date()) -> SurveyState {
        guard isUnlocked else {
            return SurveyState(canSurvey: false, cooldownRemaining: 0, isInRange: false)
        }

        let isInRange = playerLocation.map { $0.distance(from: discovery.location) <= interactionRadius } ?? false
        let cooldownRemaining = cooldownRemaining(for: discovery, now: now)
        return SurveyState(canSurvey: isInRange && cooldownRemaining <= 0, cooldownRemaining: cooldownRemaining, isInRange: isInRange)
    }

    @discardableResult
    func recordSurvey(for discovery: Discovery, now: Date = Date()) -> Bool {
        guard cooldownRemaining(for: discovery, now: now) <= 0 else { return false }
        lastSurveyDatesByDiscoveryID[discovery.id] = now
        totalSurveyXP += surveyXPReward
        persistSurveyDates()
        userDefaults.set(totalSurveyXP, forKey: totalSurveyXPKey)
        return true
    }

    func cooldownRemaining(for discovery: Discovery, now: Date = Date()) -> TimeInterval {
        guard let lastSurveyDate = lastSurveyDatesByDiscoveryID[discovery.id] else { return 0 }
        let nextAvailableDate = lastSurveyDate.addingTimeInterval(cooldownDuration)
        return max(0, nextAvailableDate.timeIntervalSince(now))
    }

    func resetProgress() {
        lastSurveyDatesByDiscoveryID = [:]
        totalSurveyXP = 0
        userDefaults.removeObject(forKey: lastSurveyDatesKey)
        userDefaults.removeObject(forKey: totalSurveyXPKey)
    }

    private func persistSurveyDates() {
        let payload = lastSurveyDatesByDiscoveryID.reduce(into: [String: TimeInterval]()) { result, pair in
            result[pair.key.uuidString] = pair.value.timeIntervalSince1970
        }
        userDefaults.set(payload, forKey: lastSurveyDatesKey)
    }

    private static func loadSurveyDates(from userDefaults: UserDefaults, key: String) -> [Discovery.ID: Date] {
        guard let payload = userDefaults.dictionary(forKey: key) as? [String: TimeInterval] else { return [:] }
        return payload.reduce(into: [Discovery.ID: Date]()) { result, pair in
            guard let id = UUID(uuidString: pair.key) else { return }
            result[id] = Date(timeIntervalSince1970: pair.value)
        }
    }
}
