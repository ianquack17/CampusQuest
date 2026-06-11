import CoreLocation
import Foundation

enum DiscoveryCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case art = "Art"
    case landmark = "Landmark"
    case history = "History"
    case secret = "Secret"
    case studentFavorite = "Student Favorite"

    var id: String { rawValue }
}

enum DiscoveryRarity: String, Codable, CaseIterable, Hashable {
    case common = "Common"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"

    var xpReward: Int {
        switch self {
        case .common: return 40
        case .rare: return 80
        case .epic: return 140
        case .legendary: return 250
        }
    }
}

/// Collectible campus find. Discoveries are separate from quests: they unlock passively
/// when the player enters range and are intended to support exploration, events, badges,
/// teams, and collection-based progression later.
struct Discovery: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let description: String
    let category: DiscoveryCategory
    let rarity: DiscoveryRarity
    let latitude: Double
    let longitude: Double
    let discoveryRadius: CLLocationDistance
    let xpReward: Int
    let iconName: String

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}

extension Discovery {
    static let sampleDiscoveries: [Discovery] = [
        Discovery(id: UUID(uuidString: "6D980F67-971F-477A-921A-716B2A8F6501")!, title: "Mary Idema Pew Library", description: "A campus study hub with glassy views, quiet corners, and late-night project energy.", category: .landmark, rarity: .rare, latitude: 42.96315, longitude: -85.88610, discoveryRadius: 45, xpReward: DiscoveryRarity.rare.xpReward, iconName: "book.closed.fill"),
        Discovery(id: UUID(uuidString: "67A762B7-B176-4A19-A0B3-A25EE082E7E2")!, title: "Kirkhof Center", description: "The student-life crossroads for food, meetings, events, and between-class momentum.", category: .studentFavorite, rarity: .rare, latitude: 42.96395, longitude: -85.88885, discoveryRadius: 45, xpReward: DiscoveryRarity.rare.xpReward, iconName: "person.3.fill"),
        Discovery(id: UUID(uuidString: "5C4BE893-996D-4376-900E-2C6726ED7871")!, title: "Cook Carillon Tower", description: "The iconic clock tower soundtracking walks across Allendale campus.", category: .landmark, rarity: .epic, latitude: 42.96365, longitude: -85.88815, discoveryRadius: 40, xpReward: DiscoveryRarity.epic.xpReward, iconName: "bell.fill"),
        Discovery(id: UUID(uuidString: "99866B15-017D-4C65-86F3-4D8E4CCCF412")!, title: "Lubbers Stadium", description: "Home-field energy for Laker football and big blue-and-gold Saturdays.", category: .landmark, rarity: .rare, latitude: 42.96515, longitude: -85.89215, discoveryRadius: 55, xpReward: DiscoveryRarity.rare.xpReward, iconName: "sportscourt.fill"),
        Discovery(id: UUID(uuidString: "19E6BC62-B551-476A-A683-A938E3032631")!, title: "The Arboretum Path", description: "A quieter green route where campus starts to feel like a tiny adventure map.", category: .secret, rarity: .epic, latitude: 42.96180, longitude: -85.89025, discoveryRadius: 55, xpReward: DiscoveryRarity.epic.xpReward, iconName: "leaf.fill"),
        Discovery(id: UUID(uuidString: "75982EA8-02CB-4734-8D9D-1D1695108EF7")!, title: "Zumberge Pond View", description: "A scenic water-side pause tucked into the rhythm of campus walking paths.", category: .studentFavorite, rarity: .common, latitude: 42.96255, longitude: -85.88955, discoveryRadius: 45, xpReward: DiscoveryRarity.common.xpReward, iconName: "water.waves"),
        Discovery(id: UUID(uuidString: "D9B32E99-55D1-480A-8195-026832B628D4")!, title: "Padnos Hall", description: "A science stop for labs, lectures, and future problem-solvers.", category: .history, rarity: .common, latitude: 42.96455, longitude: -85.88685, discoveryRadius: 45, xpReward: DiscoveryRarity.common.xpReward, iconName: "atom"),
        Discovery(id: UUID(uuidString: "8AB89C1F-BA53-48EB-9E58-40D508463B58")!, title: "Mackinac Hall", description: "One of the academic anchors where plenty of class routes begin and end.", category: .history, rarity: .common, latitude: 42.96465, longitude: -85.88915, discoveryRadius: 45, xpReward: DiscoveryRarity.common.xpReward, iconName: "building.2.fill"),
        Discovery(id: UUID(uuidString: "D15B7ED9-A7F9-46DD-A48D-C43AA34EBCF1")!, title: "Lake Ontario Hall", description: "A classroom waypoint with the steady hum of campus schedules.", category: .history, rarity: .common, latitude: 42.96245, longitude: -85.88775, discoveryRadius: 45, xpReward: DiscoveryRarity.common.xpReward, iconName: "graduationcap.fill"),
        Discovery(id: UUID(uuidString: "A693CB71-A41C-4E31-8DA2-9F19CD13105D")!, title: "Performing Arts Center", description: "A creative landmark for rehearsals, concerts, theatre, and campus storytelling.", category: .art, rarity: .rare, latitude: 42.96195, longitude: -85.88675, discoveryRadius: 45, xpReward: DiscoveryRarity.rare.xpReward, iconName: "theatermasks.fill"),
        Discovery(id: UUID(uuidString: "1ECF6D0D-419D-4F07-A1E8-75069EA085FE")!, title: "Outdoor Sculpture Walk", description: "Placeholder art waypoint for one of the pieces that makes campus feel curated.", category: .art, rarity: .epic, latitude: 42.96295, longitude: -85.88720, discoveryRadius: 40, xpReward: DiscoveryRarity.epic.xpReward, iconName: "paintpalette.fill"),
        Discovery(id: UUID(uuidString: "463E247E-E11F-4143-AB62-379C089DA92E")!, title: "Little Mac Bridge", description: "A favorite campus crossing and tiny landmark for getting your bearings.", category: .studentFavorite, rarity: .rare, latitude: 42.96385, longitude: -85.89005, discoveryRadius: 40, xpReward: DiscoveryRarity.rare.xpReward, iconName: "figure.walk"),
        Discovery(id: UUID(uuidString: "7D5976AD-FA16-4132-9F47-089667B3C958")!, title: "Laker Store Stop", description: "A blue-and-gold gear checkpoint for campus pride and emergency hoodie quests.", category: .studentFavorite, rarity: .common, latitude: 42.96415, longitude: -85.88845, discoveryRadius: 40, xpReward: DiscoveryRarity.common.xpReward, iconName: "bag.fill"),
        Discovery(id: UUID(uuidString: "F5B6BE12-47CB-4C53-B762-B3D97698B37B")!, title: "Marketplace Commons", description: "A reliable gathering point when food, friends, and timing all line up.", category: .studentFavorite, rarity: .common, latitude: 42.96435, longitude: -85.88785, discoveryRadius: 45, xpReward: DiscoveryRarity.common.xpReward, iconName: "fork.knife"),
        Discovery(id: UUID(uuidString: "6EEA8D9C-CB4B-4DF9-8BC3-AD4987852D9B")!, title: "Ravine Edge", description: "A tucked-away nature edge that rewards wandering off the fastest route.", category: .secret, rarity: .legendary, latitude: 42.96095, longitude: -85.88895, discoveryRadius: 55, xpReward: DiscoveryRarity.legendary.xpReward, iconName: "tree.fill"),
        Discovery(id: UUID(uuidString: "34E92D6C-05F0-4B23-B98E-BA6E21697FC3")!, title: "Recreation Center", description: "A movement hub for workouts, pickup games, and burning off study static.", category: .studentFavorite, rarity: .rare, latitude: 42.96575, longitude: -85.88685, discoveryRadius: 50, xpReward: DiscoveryRarity.rare.xpReward, iconName: "figure.run"),
        Discovery(id: UUID(uuidString: "45F1503A-F9D3-417D-BA44-CE0766F541F3")!, title: "Fieldhouse Entrance", description: "A classic athletics gateway with plenty of event-day foot traffic.", category: .landmark, rarity: .common, latitude: 42.96610, longitude: -85.88775, discoveryRadius: 50, xpReward: DiscoveryRarity.common.xpReward, iconName: "figure.basketball"),
        Discovery(id: UUID(uuidString: "52134317-BF59-4C93-B840-5167967D2A83")!, title: "Laker Village Green", description: "A residential waypoint where campus life slows down into hangout mode.", category: .studentFavorite, rarity: .common, latitude: 42.96655, longitude: -85.88965, discoveryRadius: 55, xpReward: DiscoveryRarity.common.xpReward, iconName: "house.fill"),
        Discovery(id: UUID(uuidString: "65082BE4-9DA6-4688-A306-29BDCB8716BC")!, title: "Blue Connection", description: "A quick-stop campus favorite for food, supplies, and between-class saves.", category: .studentFavorite, rarity: .common, latitude: 42.96485, longitude: -85.88855, discoveryRadius: 40, xpReward: DiscoveryRarity.common.xpReward, iconName: "takeoutbag.and.cup.and.straw.fill"),
        Discovery(id: UUID(uuidString: "F2D32D8D-1EA5-45E2-9BF2-139F68C23672")!, title: "Hidden Study Nook", description: "A placeholder secret for the kind of quiet spot students trade like treasure maps.", category: .secret, rarity: .epic, latitude: 42.96305, longitude: -85.88555, discoveryRadius: 35, xpReward: DiscoveryRarity.epic.xpReward, iconName: "sparkles"),
        Discovery(id: UUID(uuidString: "F5E741EF-935D-4FB0-A08C-57632C9F7502")!, title: "Founders Marker", description: "A history waypoint honoring the story behind the campus players explore today.", category: .history, rarity: .rare, latitude: 42.96225, longitude: -85.88895, discoveryRadius: 40, xpReward: DiscoveryRarity.rare.xpReward, iconName: "scroll.fill")
    ]
}
