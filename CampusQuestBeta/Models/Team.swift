import SwiftUI

enum Team: String, CaseIterable, Identifiable, Codable, Hashable {
    case harborGuard = "Harbor Guard"
    case stormChasers = "Storm Chasers"
    case ironFleet = "Iron Fleet"
    case deepwaterSociety = "Deepwater Society"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .harborGuard: return "shield.fill"
        case .stormChasers: return "cloud.bolt.rain.fill"
        case .ironFleet: return "ferry.fill"
        case .deepwaterSociety: return "moon.stars.fill"
        }
    }

    var color: Color {
        switch self {
        case .harborGuard: return GameTheme.lakerBlue
        case .stormChasers: return Color(red: 0.12, green: 0.62, blue: 0.95)
        case .ironFleet: return Color(red: 0.42, green: 0.44, blue: 0.50)
        case .deepwaterSociety: return Color(red: 0.28, green: 0.18, blue: 0.62)
        }
    }

    var motto: String {
        switch self {
        case .harborGuard: return "Hold the docks. Guide the way."
        case .stormChasers: return "Move fast. Claim the horizon."
        case .ironFleet: return "Steady routes. Unbreakable control."
        case .deepwaterSociety: return "Find the hidden currents."
        }
    }
}
