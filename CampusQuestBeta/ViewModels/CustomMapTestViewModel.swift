import Combine
import CoreLocation
import Foundation

/// Test-only view model for the custom campus map asset. This deliberately stays separate
/// from QuestMapViewModel so the MapKit gameplay path remains easy to restore.
final class CustomMapTestViewModel: ObservableObject {
    struct CampusBounds: Equatable {
        let north: Double
        let south: Double
        let west: Double
        let east: Double

        static let gvsuCustomMap = CampusBounds(
            north: 42.972765,
            south: 42.955320,
            west: -85.904686,
            east: -85.875899
        )
    }

    struct NormalizedMapPosition: Equatable {
        let x: Double
        let y: Double
        let isInsideBounds: Bool
    }

    @Published private(set) var playerLocation: CLLocation?
    @Published private(set) var playerMapPosition = NormalizedMapPosition(x: 0.5, y: 0.5, isInsideBounds: true)
    @Published var isCoordinateDebugVisible = true

    let playerLocationManager: PlayerLocationManager
    let bounds: CampusBounds
    let modelResourceName = "gvsu_test_one"
    let modelResourceExtension = "usdc"

    private var cancellables: Set<AnyCancellable> = []

    init(
        playerLocationManager: PlayerLocationManager = PlayerLocationManager(),
        bounds: CampusBounds = .gvsuCustomMap
    ) {
        self.playerLocationManager = playerLocationManager
        self.bounds = bounds
        bindLocation()
        updatePlayerLocation(playerLocationManager.currentLocation)
    }

    func start() {
        playerLocationManager.requestLocationAccessIfNeeded()
    }

    func normalizedPosition(for coordinate: CLLocationCoordinate2D) -> NormalizedMapPosition {
        let rawX = (coordinate.longitude - bounds.west) / (bounds.east - bounds.west)
        let rawY = (bounds.north - coordinate.latitude) / (bounds.north - bounds.south)
        let clampedX = min(max(rawX, 0), 1)
        let clampedY = min(max(rawY, 0), 1)
        let isInside = rawX >= 0 && rawX <= 1 && rawY >= 0 && rawY <= 1
        return NormalizedMapPosition(x: clampedX, y: clampedY, isInsideBounds: isInside)
    }

    func formattedCoordinateText() -> String {
        guard let coordinate = playerLocation?.coordinate else {
            return "lat: unavailable, lon: unavailable"
        }
        return String(format: "lat: %.6f, lon: %.6f", coordinate.latitude, coordinate.longitude)
    }

    func formattedMapPositionText() -> String {
        String(format: "map x: %.1f%%, y: %.1f%%", playerMapPosition.x * 100, playerMapPosition.y * 100)
    }

    private func bindLocation() {
        playerLocationManager.$currentLocation
            .receive(on: DispatchQueue.main)
            .sink { [weak self] location in
                self?.updatePlayerLocation(location)
            }
            .store(in: &cancellables)
    }

    private func updatePlayerLocation(_ location: CLLocation?) {
        playerLocation = location
        if let coordinate = location?.coordinate {
            playerMapPosition = normalizedPosition(for: coordinate)
        }
    }
}
