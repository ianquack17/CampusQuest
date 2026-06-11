import MapKit
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = QuestMapViewModel()
    @State private var cameraPosition: MapCameraPosition = .region(.gvsuCampus)
    @State private var selectedQuestID: Quest.ID?
    @State private var activeNavigation: MapNavigationDestination?
    @State private var isHarborPresented = false
    @State private var isHarborUnavailablePresented = false
    @State private var isAnchorMenuOpen = false
    @State private var cameraHeading: CLLocationDirection = 0
    @State private var cameraDistance: CLLocationDistance = 650
    @State private var cameraPitch: CGFloat = 46
    @State private var orbitStartHeading: CLLocationDirection?
    @State private var zoomStartDistance: CLLocationDistance?

    private let minimumCameraDistance: CLLocationDistance = 220
    private let maximumCameraDistance: CLLocationDistance = 1_700
    private let maximumCameraPitch: CGFloat = 62

    var body: some View {
        ZStack(alignment: .topLeading) {
            Map(position: $cameraPosition, interactionModes: [], selection: $selectedQuestID) {
                MapFogLayer(
                    isFogVisible: viewModel.isFogVisible,
                    isInternalTileGridVisible: viewModel.isInternalTileGridVisible,
                    revealPoints: viewModel.revealPoints,
                    currentPlayerCoordinate: viewModel.playerLocation?.coordinate,
                    currentRevealRadius: viewModel.currentRevealRadius,
                    tileDebugOverlay: viewModel.fogTiles
                )

                playerAnnotation

                ForEach(viewModel.quests) { quest in
                    Annotation(quest.title, coordinate: quest.coordinate) {
                        Button {
                            selectedQuestID = quest.id
                            viewModel.selectedQuest = quest
                        } label: {
                            QuestMarkerView(status: viewModel.status(for: quest), points: quest.points)
                        }
                        .buttonStyle(.plain)
                    }
                    .tag(quest.id)
                }

                ForEach(viewModel.discoveries) { discovery in
                    Annotation(discovery.title, coordinate: discovery.coordinate) {
                        Button {
                            viewModel.selectedDiscovery = discovery
                        } label: {
                            DiscoveryMarkerView(discovery: discovery, status: viewModel.status(for: discovery))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Annotation(viewModel.harborLocation.title, coordinate: viewModel.harborLocation.coordinate) {
                    Button {
                        if viewModel.isNearHarbor() {
                            isHarborPresented = true
                        } else {
                            isHarborUnavailablePresented = true
                        }
                    } label: {
                        HarborMarkerView(isNearby: viewModel.isNearHarbor())
                    }
                    .buttonStyle(.plain)
                }
            }
            .mapStyle(.standard(elevation: .realistic, pointsOfInterest: .all, showsTraffic: false))
            .mapControls {
                MapCompass()
                MapScaleView()
                MapUserLocationButton()
            }
            .ignoresSafeArea()
            .onAppear {
                viewModel.start()
                updatePlayerCamera()
            }
            .onChange(of: viewModel.playerLocation) { _, _ in
                updatePlayerCamera()
            }
            .onChange(of: selectedQuestID) { _, questID in
                viewModel.selectedQuest = viewModel.quests.first { $0.id == questID }
            }
            .sheet(item: $viewModel.selectedQuest, onDismiss: {
                selectedQuestID = nil
            }) { quest in
                QuestDetailSheet(viewModel: viewModel, quest: quest)
            }
            .sheet(item: $activeNavigation) { destination in
                navigationSheet(for: destination)
            }
            .sheet(item: $viewModel.selectedDiscovery) { discovery in
                DiscoveryDetailView(viewModel: viewModel, discovery: discovery)
            }
            .sheet(isPresented: $isHarborPresented) {
                HarborView(viewModel: viewModel)
            }
            .sheet(isPresented: $isHarborUnavailablePresented) {
                GamePlaceholderView(
                    title: "Harbor Out of Range",
                    subtitle: "Head to Kirkhof Center to open The Harbor. Current distance: \(viewModel.harborDistanceText()).",
                    iconName: "anchor.fill"
                )
            }
            .fullScreenCover(item: $viewModel.rewardEvent) { reward in
                QuestCompletionRewardView(reward: reward) {
                    viewModel.rewardEvent = nil
                }
            }
            .fullScreenCover(item: $viewModel.discoveryUnlockEvent) { event in
                DiscoveryUnlockView(event: event) {
                    viewModel.dismissDiscoveryUnlockEvent()
                }
            }
            .simultaneousGesture(orbitGesture)
            .simultaneousGesture(zoomGesture)
            .simultaneousGesture(
                TapGesture()
                    .onEnded { collapseAnchorMenu() }
            )

            VStack(alignment: .leading, spacing: 12) {
                PlayerHUDView(
                    progress: viewModel.playerProgress,
                    totalPoints: viewModel.totalPoints,
                    harborTokens: viewModel.harborTokens,
                    selectedTeam: viewModel.selectedTeam
                )

                #if DEBUG
                DebugMovementPanelView(
                    playerLocationManager: viewModel.playerLocationManager,
                    quests: viewModel.quests,
                    isFogVisible: $viewModel.isFogVisible,
                    isInternalTileGridVisible: $viewModel.isInternalTileGridVisible,
                    onClearRevealPoints: viewModel.clearFogRevealPointsForDebugTesting,
                    onResetAccount: viewModel.resetAccountForDebugTesting
                )
                .frame(maxWidth: 360)
                #endif
            }
            .padding(.leading, 16)
            .padding(.top, 12)

            VStack {
                Spacer()
                AnchorMenuView(isOpen: $isAnchorMenuOpen) { action in
                    activeNavigation = MapNavigationDestination(action: action)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 10)
            }
            .ignoresSafeArea(.keyboard)
        }
        .overlay(alignment: .bottom) {
            if let surveyRewardEvent = viewModel.surveyRewardEvent {
                SurveyRewardToastView(event: surveyRewardEvent)
                    .padding(.bottom, 112)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.surveyRewardEvent = nil
                            }
                        }
                    }
            }

            if let explorationEvent = viewModel.explorationDiscoveryEvent {
                ExplorationDiscoveryToastView(event: explorationEvent)
                    .padding(.bottom, 112)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                viewModel.explorationDiscoveryEvent = nil
                            }
                        }
                    }
            }
        }
    }

    private var orbitGesture: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                collapseAnchorMenu()
                if orbitStartHeading == nil {
                    orbitStartHeading = cameraHeading
                }

                let startingHeading = orbitStartHeading ?? cameraHeading
                cameraHeading = normalizedHeading(startingHeading - value.translation.width * 0.35)
                updatePlayerCamera(animated: false)
            }
            .onEnded { _ in
                orbitStartHeading = nil
            }
    }

    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                collapseAnchorMenu()
                if zoomStartDistance == nil {
                    zoomStartDistance = cameraDistance
                }

                let startingDistance = zoomStartDistance ?? cameraDistance
                cameraDistance = clampedDistance(startingDistance / Double(scale))
                cameraPitch = pitch(for: cameraDistance)
                updatePlayerCamera(animated: false)
            }
            .onEnded { _ in
                zoomStartDistance = nil
            }
    }

    private func updatePlayerCamera(animated: Bool = true) {
        guard let coordinate = viewModel.playerLocation?.coordinate else { return }
        cameraPitch = pitch(for: cameraDistance)
        let camera = MapCamera(
            centerCoordinate: coordinate,
            distance: cameraDistance,
            heading: cameraHeading,
            pitch: cameraPitch
        )

        if animated {
            withAnimation(.easeOut(duration: 0.18)) {
                cameraPosition = .camera(camera)
            }
        } else {
            cameraPosition = .camera(camera)
        }
    }

    private func pitch(for distance: CLLocationDistance) -> CGFloat {
        let zoomProgress = 1 - ((distance - minimumCameraDistance) / (maximumCameraDistance - minimumCameraDistance))
        let clampedProgress = min(max(zoomProgress, 0), 1)
        return maximumCameraPitch * clampedProgress
    }

    private func clampedDistance(_ distance: CLLocationDistance) -> CLLocationDistance {
        min(max(distance, minimumCameraDistance), maximumCameraDistance)
    }

    private func normalizedHeading(_ heading: CLLocationDirection) -> CLLocationDirection {
        let normalized = heading.truncatingRemainder(dividingBy: 360)
        return normalized >= 0 ? normalized : normalized + 360
    }

    private func collapseAnchorMenu() {
        guard isAnchorMenuOpen else { return }
        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
            isAnchorMenuOpen = false
        }
    }

    @ViewBuilder
    private func navigationSheet(for destination: MapNavigationDestination) -> some View {
        switch destination.action {
        case .quests:
            DiscoveryLogView(viewModel: viewModel, title: "Quest Board", initialFilter: .open)
        case .discoveries:
            DiscoveryCollectionView(viewModel: viewModel)
        case .exploration:
            ExplorationView(viewModel: viewModel)
        case .profile:
            ProfileView(viewModel: viewModel)
        }
    }

    @MapContentBuilder
    private var playerAnnotation: some MapContent {
        if viewModel.playerLocationManager.mode == .debug, let coordinate = viewModel.playerLocation?.coordinate {
            Annotation("Player", coordinate: coordinate) {
                ZStack {
                    Circle()
                        .fill(GameTheme.lakerGold.opacity(0.24))
                        .frame(width: 58, height: 58)
                    Image(systemName: "figure.walk.circle.fill")
                        .font(.system(size: 34, weight: .black))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, GameTheme.lakerBlue)
                        .shadow(radius: 4)
                }
            }
        } else {
            UserAnnotation()
        }
    }
}

private struct MapNavigationDestination: Identifiable {
    let action: AnchorMenuAction
    var id: String { action.id }
}

private extension MKCoordinateRegion {
    static let gvsuCampus = MKCoordinateRegion(
        center: .gvsuCampusCenter,
        span: MKCoordinateSpan(latitudeDelta: 0.018, longitudeDelta: 0.018)
    )
}

#Preview {
    ContentView()
}
