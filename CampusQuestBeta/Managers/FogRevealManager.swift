import CoreLocation
import Foundation

/// Records circular reveal stamps for the fog visual. This intentionally does not award XP
/// or affect exploration completion; ExplorationManager remains the progression source of truth.
final class FogRevealManager: ObservableObject {
    @Published private(set) var revealPoints: [RevealPoint]

    let revealRadius: CLLocationDistance
    let minimumDistanceBetweenRevealPoints: CLLocationDistance

    private let revealPointsKey = "fogRevealPoints"
    private let userDefaults: UserDefaults

    init(
        revealRadius: CLLocationDistance = 50,
        minimumDistanceBetweenRevealPoints: CLLocationDistance = 15,
        userDefaults: UserDefaults = .standard
    ) {
        self.revealRadius = revealRadius
        self.minimumDistanceBetweenRevealPoints = minimumDistanceBetweenRevealPoints
        self.userDefaults = userDefaults
        self.revealPoints = Self.loadRevealPoints(from: userDefaults, key: revealPointsKey)
    }

    @discardableResult
    func recordRevealPointIfNeeded(for location: CLLocation?, now: Date = Date()) -> Bool {
        guard let location else { return false }

        if let lastPoint = revealPoints.first,
           location.distance(from: lastPoint.location) < minimumDistanceBetweenRevealPoints {
            return false
        }

        let coordinate = location.coordinate
        let point = RevealPoint(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            radius: revealRadius,
            timestamp: now
        )
        revealPoints.insert(point, at: 0)
        persistRevealPoints()
        return true
    }

    func clearRevealPoints() {
        revealPoints = []
        userDefaults.removeObject(forKey: revealPointsKey)
    }

    private func persistRevealPoints() {
        guard let data = try? JSONEncoder().encode(revealPoints) else { return }
        userDefaults.set(data, forKey: revealPointsKey)
    }

    private static func loadRevealPoints(from userDefaults: UserDefaults, key: String) -> [RevealPoint] {
        guard let data = userDefaults.data(forKey: key),
              let points = try? JSONDecoder().decode([RevealPoint].self, from: data) else { return [] }
        return points
    }
}
