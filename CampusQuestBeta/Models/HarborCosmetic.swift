import Foundation

enum HarborCosmetic: String, CaseIterable, Identifiable, Codable {
    case starterCanoe = "Starter Canoe"
    case blueSailboat = "Blue Sailboat"
    case greatLakesFreighter = "Great Lakes Freighter"

    var id: String { rawValue }

    var cost: Int {
        switch self {
        case .starterCanoe: return 0
        case .blueSailboat: return 50
        case .greatLakesFreighter: return 150
        }
    }

    var iconName: String {
        switch self {
        case .starterCanoe: return "water.waves"
        case .blueSailboat: return "sailboat.fill"
        case .greatLakesFreighter: return "ferry.fill"
        }
    }

    var flavorText: String {
        switch self {
        case .starterCanoe: return "Reliable, scrappy, and already yours."
        case .blueSailboat: return "A clean blue sail for stylish campus cruising."
        case .greatLakesFreighter: return "Big Laker energy. Subtle? Absolutely not."
        }
    }
}
