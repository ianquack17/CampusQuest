import CoreLocation
import Foundation

/// A square-ish campus exploration cell. Coordinates are stored as raw latitude/longitude
/// so tile discovery can be persisted and tested without MapKit-specific storage.
struct ExplorationTile: Identifiable, Hashable {
    let id: String
    let latitude: Double
    let longitude: Double
    let latitudeDelta: Double
    let longitudeDelta: Double
    let districtID: District.ID

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }

    var polygonCoordinates: [CLLocationCoordinate2D] {
        let halfLat = latitudeDelta / 2
        let halfLon = longitudeDelta / 2
        return [
            CLLocationCoordinate2D(latitude: latitude - halfLat, longitude: longitude - halfLon),
            CLLocationCoordinate2D(latitude: latitude - halfLat, longitude: longitude + halfLon),
            CLLocationCoordinate2D(latitude: latitude + halfLat, longitude: longitude + halfLon),
            CLLocationCoordinate2D(latitude: latitude + halfLat, longitude: longitude - halfLon)
        ]
    }

    func contains(_ coordinate: CLLocationCoordinate2D) -> Bool {
        abs(coordinate.latitude - latitude) <= latitudeDelta / 2 &&
        abs(coordinate.longitude - longitude) <= longitudeDelta / 2
    }
}
