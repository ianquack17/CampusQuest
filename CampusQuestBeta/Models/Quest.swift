import CoreLocation
import Foundation

enum QuestCategory: String, Codable, CaseIterable, Hashable {
    case landmark = "Landmark"
    case knowledge = "Knowledge"
    case residence = "Residence"
    case exploration = "Exploration"

    var iconName: String {
        switch self {
        case .landmark: return "building.columns.fill"
        case .knowledge: return "book.closed.fill"
        case .residence: return "house.fill"
        case .exploration: return "safari.fill"
        }
    }
}

/// Static quest definition used by the map and completion systems.
/// Keeping coordinates directly on the model makes sample/local quests easy to seed now,
/// while still allowing a server-backed source later.
struct Quest: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let description: String
    let category: QuestCategory
    let latitude: Double
    let longitude: Double
    let points: Int
    let completionRadius: CLLocationDistance

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}

extension Quest {
    static let sampleQuests: [Quest] = [
        Quest(
            id: UUID(uuidString: "D1377D8B-FF95-4A61-8C74-5D1F42857C01")!,
            title: "Clock Tower Check-In",
            description: "Visit the Cook Carillon Tower and log your first campus landmark discovery.",
            category: .landmark,
            latitude: 42.96365,
            longitude: -85.88815,
            points: 100,
            completionRadius: 35
        ),
        Quest(
            id: UUID(uuidString: "1A9F2602-D341-44C4-AEE3-D481F46E7F64")!,
            title: "Library Scout",
            description: "Find the Mary Idema Pew Library and scout it as a future knowledge hub.",
            category: .knowledge,
            latitude: 42.96315,
            longitude: -85.88610,
            points: 125,
            completionRadius: 40
        ),
        Quest(
            id: UUID(uuidString: "A62555DE-4929-4A83-A429-7D9207B3A978")!,
            title: "Laker Village Waypoint",
            description: "Reach the edge of Laker Village and mark a residential exploration waypoint.",
            category: .residence,
            latitude: 42.96655,
            longitude: -85.88965,
            points: 150,
            completionRadius: 45
        )
    ]
}
