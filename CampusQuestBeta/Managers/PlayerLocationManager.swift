import CoreLocation
import Foundation

/// Separates player position from the map UI. Real GPS powers production behavior, while
/// debug mode gives deterministic movement for testing location-gated quests from a desk.
final class PlayerLocationManager: NSObject, ObservableObject {
    enum Mode: String, CaseIterable, Identifiable {
        case realGPS = "Real GPS"
        case debug = "Debug"

        var id: String { rawValue }
    }

    @Published var mode: Mode {
        didSet { handleModeChange() }
    }
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var currentLocation: CLLocation?

    private let manager = CLLocationManager()
    private var debugCoordinate: CLLocationCoordinate2D

    init(mode: Mode = PlayerLocationManager.defaultMode) {
        self.mode = mode
        self.debugCoordinate = .gvsuCampusCenter
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 5
        authorizationStatus = manager.authorizationStatus
        handleModeChange()
    }

    func requestLocationAccessIfNeeded() {
        guard mode == .realGPS else { return }

        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.startUpdatingLocation()
        case .denied, .restricted:
            break
        @unknown default:
            break
        }
    }

    func moveDebugPlayer(direction: DebugMovementDirection) {
        guard mode == .debug else { return }
        debugCoordinate = debugCoordinate.moved(direction: direction, meters: 10)
        publishDebugLocation()
    }

    func teleportToQuest(_ quest: Quest) {
        mode = .debug
        debugCoordinate = quest.coordinate
        publishDebugLocation()
    }

    private func handleModeChange() {
        switch mode {
        case .realGPS:
            currentLocation = nil
            requestLocationAccessIfNeeded()
        case .debug:
            manager.stopUpdatingLocation()
            publishDebugLocation()
        }
    }

    private func publishDebugLocation() {
        currentLocation = CLLocation(latitude: debugCoordinate.latitude, longitude: debugCoordinate.longitude)
    }
}

extension PlayerLocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        if mode == .realGPS && (authorizationStatus == .authorizedAlways || authorizationStatus == .authorizedWhenInUse) {
            manager.startUpdatingLocation()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard mode == .realGPS else { return }
        currentLocation = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        guard mode == .realGPS else { return }
        currentLocation = nil
    }
}

extension PlayerLocationManager {
    static var defaultMode: Mode {
        #if DEBUG
        return .debug
        #else
        return .realGPS
        #endif
    }
}
