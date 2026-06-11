import Foundation

final class TeamManager: ObservableObject {
    @Published private(set) var selectedTeam: Team?

    private let selectedTeamKey = "selectedTeam"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.selectedTeam = Team(rawValue: userDefaults.string(forKey: selectedTeamKey) ?? "")
    }

    func selectTeam(_ team: Team) {
        selectedTeam = team
        userDefaults.set(team.rawValue, forKey: selectedTeamKey)
    }

    func resetSelection() {
        selectedTeam = nil
        userDefaults.removeObject(forKey: selectedTeamKey)
    }
}
