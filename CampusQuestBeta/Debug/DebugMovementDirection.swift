import CoreLocation
import Foundation

/// Developer-only compass directions used by the debug movement controls.
enum DebugMovementDirection {
    case north
    case south
    case east
    case west
}

extension CLLocationCoordinate2D {
    static let gvsuCampusCenter = CLLocationCoordinate2D(latitude: 42.9634, longitude: -85.8882)

    func moved(direction: DebugMovementDirection, meters: CLLocationDistance) -> CLLocationCoordinate2D {
        let earthRadiusMeters = 6_378_137.0
        let latitudeDelta = meters / earthRadiusMeters * 180.0 / .pi
        let longitudeDelta = meters / (earthRadiusMeters * cos(latitude * .pi / 180.0)) * 180.0 / .pi

        switch direction {
        case .north:
            return CLLocationCoordinate2D(latitude: latitude + latitudeDelta, longitude: longitude)
        case .south:
            return CLLocationCoordinate2D(latitude: latitude - latitudeDelta, longitude: longitude)
        case .east:
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude + longitudeDelta)
        case .west:
            return CLLocationCoordinate2D(latitude: latitude, longitude: longitude - longitudeDelta)
        }
    }
}
