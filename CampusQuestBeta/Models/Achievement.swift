import Foundation

struct Achievement: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let threshold: Double
    let iconName: String

    static let explorationAchievements: [Achievement] = [
        Achievement(id: "explorer-i", title: "Explorer I", description: "Reveal 10% of campus.", threshold: 0.10, iconName: "figure.walk.circle.fill"),
        Achievement(id: "explorer-ii", title: "Explorer II", description: "Reveal 25% of campus.", threshold: 0.25, iconName: "map.circle.fill"),
        Achievement(id: "cartographer", title: "Cartographer", description: "Reveal 50% of campus.", threshold: 0.50, iconName: "map.fill"),
        Achievement(id: "master-explorer", title: "Master Explorer", description: "Reveal the full campus grid.", threshold: 1.0, iconName: "star.circle.fill")
    ]
}
