import CoreLocation
import Foundation

/// A visual fog reveal stamp. This is intentionally separate from exploration tiles:
/// tiles drive rewards/progress, while reveal points drive the map's fog presentation.
struct RevealPoint: Identifiable, Codable, Hashable {
    let id: UUID
    let latitude: Double
    let longitude: Double
    let radius: CLLocationDistance
    let timestamp: Date

    init(
        id: UUID = UUID(),
        latitude: Double,
        longitude: Double,
        radius: CLLocationDistance,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.timestamp = timestamp
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
