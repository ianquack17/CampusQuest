import CoreLocation
import Foundation

struct HarborLocation: Identifiable, Hashable {
    let id = UUID(uuidString: "4C57CC76-C49A-4A33-97A2-CB43F55F480C")!
    let title: String
    let description: String
    let latitude: Double
    let longitude: Double
    let interactionRadius: CLLocationDistance

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }

    static let kirkhof = HarborLocation(
        title: "The Harbor at Kirkhof",
        description: "A central campus dock for rewards, cosmetics, daily hooks, and future team systems.",
        latitude: 42.96395,
        longitude: -85.88885,
        interactionRadius: 65
    )
}
