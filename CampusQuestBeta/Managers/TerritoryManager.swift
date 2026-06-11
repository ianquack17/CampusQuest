import Foundation

final class TerritoryManager: ObservableObject {
    @Published private(set) var influenceByDistrictAndTeam: [String: [Team: Int]]
    @Published private(set) var territoryEvents: [TerritoryEvent]

    let districts: [District]
    let influenceRewardPerSurvey = 10

    private let influenceKey = "influenceByDistrictAndTeam"
    private let eventsKey = "territoryEvents"
    private let userDefaults: UserDefaults

    init(districts: [District] = District.allDistricts, userDefaults: UserDefaults = .standard) {
        self.districts = districts
        self.userDefaults = userDefaults
        self.influenceByDistrictAndTeam = Self.loadInfluence(from: userDefaults, key: influenceKey, districts: districts)
        self.territoryEvents = Self.loadEvents(from: userDefaults, key: eventsKey)
        seedPlaceholderEventsIfNeeded()
    }

    func district(containing discovery: Discovery) -> District? {
        districts.first { $0.discoveryIDs.contains(discovery.id) }
    }

    func influenceTotals(for district: District) -> [Team: Int] {
        influenceByDistrictAndTeam[district.id] ?? Self.emptyTeamTotals()
    }

    func controllingTeam(for district: District) -> Team? {
        let totals = influenceTotals(for: district)
        let sorted = totals.sorted { $0.value > $1.value }
        guard let leader = sorted.first, leader.value > 0 else { return nil }
        let tiedLeaders = sorted.filter { $0.value == leader.value }
        return tiedLeaders.count == 1 ? leader.key : nil
    }

    func totalInfluence(for district: District) -> Int {
        influenceTotals(for: district).values.reduce(0, +)
    }

    func controlPercent(for team: Team, in district: District) -> Double {
        let total = totalInfluence(for: district)
        guard total > 0 else { return 0 }
        return Double(influenceTotals(for: district)[team] ?? 0) / Double(total)
    }

    func addInfluence(team: Team, discovery: Discovery) -> TerritoryEvent? {
        guard let district = district(containing: discovery) else { return nil }
        let previousController = controllingTeam(for: district)
        var totals = influenceByDistrictAndTeam[district.id] ?? Self.emptyTeamTotals()
        totals[team, default: 0] += influenceRewardPerSurvey
        influenceByDistrictAndTeam[district.id] = totals
        persistInfluence()

        let newController = controllingTeam(for: district)
        let message: String
        if previousController != newController, let newController {
            message = "\(newController.rawValue) controls \(district.name)"
        } else if let newController, newController != team {
            message = "\(district.name) is contested"
        } else {
            message = "Your team gained influence in \(district.name)"
        }

        let event = TerritoryEvent(message: message, date: Date())
        territoryEvents.insert(event, at: 0)
        territoryEvents = Array(territoryEvents.prefix(8))
        persistEvents()
        return event
    }

    func resetProgress() {
        influenceByDistrictAndTeam = districts.reduce(into: [String: [Team: Int]]()) { result, district in
            result[district.id] = Self.emptyTeamTotals()
        }
        territoryEvents = []
        userDefaults.removeObject(forKey: influenceKey)
        userDefaults.removeObject(forKey: eventsKey)
        seedPlaceholderEventsIfNeeded()
    }

    private func seedPlaceholderEventsIfNeeded() {
        guard territoryEvents.isEmpty else { return }
        territoryEvents = [
            TerritoryEvent(message: "Library District is contested", date: Date()),
            TerritoryEvent(message: "Harbor Guard controls Athletics District", date: Date())
        ]
        persistEvents()
    }

    private func persistInfluence() {
        let payload = influenceByDistrictAndTeam.reduce(into: [String: [String: Int]]()) { result, districtPair in
            result[districtPair.key] = districtPair.value.reduce(into: [String: Int]()) { teamResult, teamPair in
                teamResult[teamPair.key.rawValue] = teamPair.value
            }
        }
        userDefaults.set(payload, forKey: influenceKey)
    }

    private func persistEvents() {
        let payload = territoryEvents.map { ["message": $0.message, "date": $0.date.timeIntervalSince1970] as [String: Any] }
        userDefaults.set(payload, forKey: eventsKey)
    }

    private static func loadInfluence(from userDefaults: UserDefaults, key: String, districts: [District]) -> [String: [Team: Int]] {
        var result = districts.reduce(into: [String: [Team: Int]]()) { partialResult, district in
            partialResult[district.id] = emptyTeamTotals()
        }

        guard let payload = userDefaults.dictionary(forKey: key) as? [String: [String: Int]] else { return result }
        for (districtID, teamPayload) in payload {
            var totals = emptyTeamTotals()
            for (teamName, value) in teamPayload {
                guard let team = Team(rawValue: teamName) else { continue }
                totals[team] = value
            }
            result[districtID] = totals
        }
        return result
    }

    private static func loadEvents(from userDefaults: UserDefaults, key: String) -> [TerritoryEvent] {
        guard let payload = userDefaults.array(forKey: key) as? [[String: Any]] else { return [] }
        return payload.compactMap { item in
            guard let message = item["message"] as? String,
                  let timestamp = item["date"] as? TimeInterval else { return nil }
            return TerritoryEvent(message: message, date: Date(timeIntervalSince1970: timestamp))
        }
    }

    private static func emptyTeamTotals() -> [Team: Int] {
        Team.allCases.reduce(into: [Team: Int]()) { result, team in result[team] = 0 }
    }
}
