import Combine
import CoreLocation
import Foundation

/// View model for the main map screen. It coordinates player location, quest progress,
/// discovery, and reward events while keeping rendering details in reusable SwiftUI views.
final class QuestMapViewModel: ObservableObject {
    @Published var selectedQuest: Quest? {
        didSet {
            if let selectedQuest {
                questManager.discover(selectedQuest)
            }
        }
    }
    @Published var rewardEvent: QuestRewardEvent?
    @Published var discoveryUnlockEvent: DiscoveryUnlockEvent?
    @Published var explorationDiscoveryEvent: ExplorationDiscoveryEvent?
    @Published var selectedDiscovery: Discovery?
    @Published var surveyRewardEvent: SurveyRewardEvent?
    @Published var isTeamSelectionPresented = false
    @Published var isFogVisible = true
    @Published var isInternalTileGridVisible = false
    @Published private(set) var playerLocation: CLLocation?
    @Published private(set) var totalPoints: Int = 0
    @Published private(set) var progressSummary = QuestProgressSummary(completed: 0, total: 0, totalScore: 0)
    @Published private(set) var discoveryProgressSummary = DiscoveryProgressSummary(unlocked: 0, total: 0, totalXP: 0)
    @Published private(set) var explorationProgressSummary = ExplorationProgressSummary(discoveredTiles: 0, totalTiles: 0, totalXP: 0)
    @Published private(set) var playerProgress = PlayerProgressSummary(totalXP: 0)
    @Published private(set) var harborTokens: Int = 0

    let questManager: QuestManager
    let discoveryManager: DiscoveryManager
    let currencyManager: CurrencyManager
    let surveyManager: SurveyManager
    let harborManager: HarborManager
    let teamManager: TeamManager
    let territoryManager: TerritoryManager
    let explorationManager: ExplorationManager
    let fogOfWarManager: FogOfWarManager
    let fogRevealManager: FogRevealManager
    let achievementManager: AchievementManager
    let playerLocationManager: PlayerLocationManager

    var quests: [Quest] { questManager.quests }
    var discoveries: [Discovery] { discoveryManager.discoveries }
    var harborLocation: HarborLocation { harborManager.harborLocation }
    var selectedTeam: Team? { teamManager.selectedTeam }
    var districts: [District] { territoryManager.districts }
    var territoryEvents: [TerritoryEvent] { territoryManager.territoryEvents }
    var fogTiles: [ExplorationTile] {
        fogOfWarManager.fogTiles(from: explorationManager.tiles, discoveredTileIDs: explorationManager.discoveredTileIDs)
    }
    var revealPoints: [RevealPoint] { fogRevealManager.revealPoints }
    var currentRevealRadius: CLLocationDistance { fogRevealManager.revealRadius }
    var explorationRecentEvents: [ExplorationDiscoveryEvent] { explorationManager.recentDiscoveryEvents }
    var achievements: [Achievement] { achievementManager.achievements }
    var completedQuestCount: Int { progressSummary.completed }
    var remainingQuestCount: Int { progressSummary.remaining }
    var discoveredQuestCount: Int { quests.filter { isDiscovered($0) }.count }

    init(
        questManager: QuestManager = QuestManager(),
        discoveryManager: DiscoveryManager = DiscoveryManager(),
        currencyManager: CurrencyManager = CurrencyManager(),
        surveyManager: SurveyManager = SurveyManager(),
        harborManager: HarborManager = HarborManager(),
        teamManager: TeamManager = TeamManager(),
        territoryManager: TerritoryManager = TerritoryManager(),
        explorationManager: ExplorationManager = ExplorationManager(),
        fogOfWarManager: FogOfWarManager = FogOfWarManager(),
        fogRevealManager: FogRevealManager = FogRevealManager(),
        achievementManager: AchievementManager = AchievementManager(),
        playerLocationManager: PlayerLocationManager = PlayerLocationManager()
    ) {
        self.questManager = questManager
        self.discoveryManager = discoveryManager
        self.currencyManager = currencyManager
        self.surveyManager = surveyManager
        self.harborManager = harborManager
        self.teamManager = teamManager
        self.territoryManager = territoryManager
        self.explorationManager = explorationManager
        self.fogOfWarManager = fogOfWarManager
        self.fogRevealManager = fogRevealManager
        self.achievementManager = achievementManager
        self.playerLocationManager = playerLocationManager
        bindState()
        refreshProgress()
        achievementManager.updateExplorationAchievements(progress: explorationManager.summary.completionPercentage)
    }

    func start() {
        playerLocationManager.requestLocationAccessIfNeeded()
    }

    func distanceText(for quest: Quest) -> String {
        formattedDistance(questManager.distance(from: playerLocation, to: quest))
    }

    func distanceText(for discovery: Discovery) -> String {
        formattedDistance(discoveryManager.distance(from: playerLocation, to: discovery))
    }

    func distance(for quest: Quest) -> CLLocationDistance? {
        questManager.distance(from: playerLocation, to: quest)
    }

    func canComplete(_ quest: Quest) -> Bool {
        questManager.canComplete(quest, playerLocation: playerLocation)
    }

    func isCompleted(_ quest: Quest) -> Bool {
        questManager.isCompleted(quest)
    }

    func isDiscovered(_ quest: Quest) -> Bool {
        questManager.isDiscovered(quest)
    }

    func status(for quest: Quest) -> QuestStatus {
        if isCompleted(quest) { return .completed }
        if canComplete(quest) { return .available }
        if isDiscovered(quest) { return .discovered }
        return .undiscovered
    }

    func isUnlocked(_ discovery: Discovery) -> Bool {
        discoveryManager.isUnlocked(discovery)
    }

    func status(for discovery: Discovery) -> DiscoveryStatus {
        discoveryManager.isUnlocked(discovery) ? .unlocked : .locked
    }

    func surveyState(for discovery: Discovery) -> SurveyState {
        surveyManager.state(
            for: discovery,
            playerLocation: playerLocation,
            isUnlocked: isUnlocked(discovery)
        )
    }

    func surveyTokenReward(for discovery: Discovery) -> Int {
        surveyManager.tokenReward(for: discovery)
    }

    var surveyInteractionRadius: Double {
        surveyManager.interactionRadius
    }

    func districtExplorationProgress() -> [DistrictExplorationProgress] {
        explorationManager.districtProgress()
    }

    func explorationProgress(for district: District) -> DistrictExplorationProgress? {
        districtExplorationProgress().first { $0.district.id == district.id }
    }

    func isAchievementUnlocked(_ achievement: Achievement) -> Bool {
        achievementManager.isUnlocked(achievement)
    }

    #if DEBUG
    func clearFogRevealPointsForDebugTesting() {
        fogRevealManager.clearRevealPoints()
        objectWillChange.send()
    }
    #endif

    func selectTeam(_ team: Team) {
        teamManager.selectTeam(team)
        isTeamSelectionPresented = false
        objectWillChange.send()
    }

    func district(for discovery: Discovery) -> District? {
        territoryManager.district(containing: discovery)
    }

    func controllingTeam(for district: District) -> Team? {
        territoryManager.controllingTeam(for: district)
    }

    func influenceTotals(for district: District) -> [Team: Int] {
        territoryManager.influenceTotals(for: district)
    }

    func controlPercent(for team: Team, in district: District) -> Double {
        territoryManager.controlPercent(for: team, in: district)
    }

    func playerTeamInfluence(in district: District) -> Int {
        guard let selectedTeam else { return 0 }
        return influenceTotals(for: district)[selectedTeam] ?? 0
    }

    var surveyInfluenceReward: Int {
        territoryManager.influenceRewardPerSurvey
    }

    func surveySelectedDiscovery() {
        guard let selectedDiscovery else { return }
        guard selectedTeam != nil else {
            isTeamSelectionPresented = true
            return
        }

        let state = surveyState(for: selectedDiscovery)
        guard state.canSurvey, surveyManager.recordSurvey(for: selectedDiscovery) else { return }

        let tokenReward = surveyManager.tokenReward(for: selectedDiscovery)
        currencyManager.awardHarborTokens(tokenReward)
        let territoryEvent = selectedTeam.flatMap { territoryManager.addInfluence(team: $0, discovery: selectedDiscovery) }
        refreshProgress()
        surveyRewardEvent = SurveyRewardEvent(
            title: selectedDiscovery.title,
            tokensEarned: tokenReward,
            xpEarned: surveyManager.surveyXPReward,
            updatedTokenBalance: currencyManager.harborTokens
        )
        if territoryEvent != nil {
            objectWillChange.send()
        }
    }

    func isNearHarbor() -> Bool {
        guard let playerLocation else { return false }
        return playerLocation.distance(from: harborLocation.location) <= harborLocation.interactionRadius
    }

    func harborDistanceText() -> String {
        formattedDistance(playerLocation?.distance(from: harborLocation.location))
    }

    func purchaseCosmetic(_ cosmetic: HarborCosmetic) {
        harborManager.purchase(cosmetic, currencyManager: currencyManager)
        refreshProgress()
        objectWillChange.send()
    }

    func selectCosmetic(_ cosmetic: HarborCosmetic) {
        harborManager.select(cosmetic)
        objectWillChange.send()
    }

    #if DEBUG
    func resetAccountForDebugTesting() {
        selectedQuest = nil
        rewardEvent = nil
        discoveryUnlockEvent = nil
        explorationDiscoveryEvent = nil
        selectedDiscovery = nil
        surveyRewardEvent = nil
        isTeamSelectionPresented = false
        pendingDiscoveryUnlockEvents = []

        questManager.resetProgress()
        discoveryManager.resetProgress()
        currencyManager.resetBalance()
        surveyManager.resetProgress()
        harborManager.resetProgress()
        teamManager.resetSelection()
        territoryManager.resetProgress()
        explorationManager.resetProgress()
        fogRevealManager.clearRevealPoints()
        achievementManager.resetProgress()

        refreshProgress()
        objectWillChange.send()
    }
    #endif

    func completeSelectedQuest() {
        guard let selectedQuest else { return }
        let previousQuestTotal = questManager.totalPoints

        if questManager.complete(selectedQuest, playerLocation: playerLocation) {
            refreshProgress()
            rewardEvent = QuestRewardEvent(
                questTitle: selectedQuest.title,
                pointsEarned: questManager.totalPoints - previousQuestTotal,
                updatedTotalScore: totalPoints
            )
        }
    }

    func dismissDiscoveryUnlockEvent() {
        discoveryUnlockEvent = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.presentNextDiscoveryUnlockIfNeeded()
        }
    }

    private func bindState() {
        playerLocationManager.$currentLocation
            .receive(on: DispatchQueue.main)
            .sink { [weak self] location in
                guard let self else { return }
                playerLocation = location
                questManager.discoverNearbyQuests(playerLocation: location)
                unlockNearbyDiscoveries(playerLocation: location)
                discoverExplorationTile(playerLocation: location)
                fogRevealManager.recordRevealPointIfNeeded(for: location)
                refreshProgress()
            }
            .store(in: &cancellables)

        questManager.$completedQuestIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshProgress() }
            .store(in: &cancellables)

        questManager.$discoveredQuestIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        discoveryManager.$unlockedDiscoveryIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshProgress() }
            .store(in: &cancellables)

        currencyManager.$harborTokens
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshProgress() }
            .store(in: &cancellables)

        surveyManager.$lastSurveyDatesByDiscoveryID
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        surveyManager.$totalSurveyXP
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshProgress() }
            .store(in: &cancellables)

        teamManager.$selectedTeam
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        territoryManager.$influenceByDistrictAndTeam
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        territoryManager.$territoryEvents
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        explorationManager.$discoveredTileIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshProgress() }
            .store(in: &cancellables)

        explorationManager.$recentDiscoveryEvents
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        fogRevealManager.$revealPoints
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)

        achievementManager.$unlockedAchievementIDs
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    private func discoverExplorationTile(playerLocation: CLLocation?) {
        guard let result = explorationManager.discoverTile(at: playerLocation) else { return }
        achievementManager.updateExplorationAchievements(progress: explorationManager.summary.completionPercentage)
        explorationDiscoveryEvent = result.event
    }

    private func unlockNearbyDiscoveries(playerLocation: CLLocation?) {
        let unlocked = discoveryManager.unlockNearbyDiscoveries(playerLocation: playerLocation)
        guard !unlocked.isEmpty else { return }

        let updatedTotalXP = questManager.totalPoints + discoveryManager.totalXP + surveyManager.totalSurveyXP
        pendingDiscoveryUnlockEvents.append(
            contentsOf: unlocked.map { DiscoveryUnlockEvent(discovery: $0, updatedTotalXP: updatedTotalXP) }
        )
        presentNextDiscoveryUnlockIfNeeded()
    }

    private func presentNextDiscoveryUnlockIfNeeded() {
        guard discoveryUnlockEvent == nil, !pendingDiscoveryUnlockEvents.isEmpty else { return }
        discoveryUnlockEvent = pendingDiscoveryUnlockEvents.removeFirst()
    }

    private func formattedDistance(_ distance: CLLocationDistance?) -> String {
        guard let distance else { return "Distance unavailable" }
        if distance >= 1_000 {
            return String(format: "%.2f km away", distance / 1_000)
        }
        return String(format: "%.0f m away", distance)
    }

    private func refreshProgress() {
        totalPoints = questManager.totalPoints + discoveryManager.totalXP + surveyManager.totalSurveyXP + explorationManager.totalXP
        progressSummary = questManager.progressSummary
        discoveryProgressSummary = discoveryManager.progressSummary
        explorationProgressSummary = explorationManager.summary
        harborTokens = currencyManager.harborTokens
        playerProgress = PlayerProgressSummary(totalXP: totalPoints)
    }

    private var pendingDiscoveryUnlockEvents: [DiscoveryUnlockEvent] = []
    private var cancellables: Set<AnyCancellable> = []
}

enum QuestStatus: Equatable {
    case undiscovered
    case discovered
    case available
    case completed

    var title: String {
        switch self {
        case .undiscovered: return "Undiscovered"
        case .discovered: return "Discovered"
        case .available: return "In Range"
        case .completed: return "Complete"
        }
    }
}


enum DiscoveryStatus: Equatable {
    case locked
    case unlocked

    var title: String {
        switch self {
        case .locked: return "Nearby Signal"
        case .unlocked: return "Discovered"
        }
    }
}
