import SwiftUI

struct CustomMapTestView: View {
    @StateObject private var viewModel = CustomMapTestViewModel()

    var body: some View {
        ZStack(alignment: .topLeading) {
            CustomCampusMapSceneView(
                modelResourceName: viewModel.modelResourceName,
                modelResourceExtension: viewModel.modelResourceExtension,
                playerPosition: viewModel.playerMapPosition
            )
            .ignoresSafeArea()
            .onAppear { viewModel.start() }

            VStack(alignment: .leading, spacing: 12) {
                headerPanel

                #if DEBUG
                DebugMovementPanelView(
                    playerLocationManager: viewModel.playerLocationManager,
                    quests: Quest.sampleQuests,
                    isFogVisible: .constant(false),
                    isInternalTileGridVisible: .constant(false),
                    onClearRevealPoints: {},
                    onResetAccount: {}
                )
                .frame(maxWidth: 360)
                #endif
            }
            .padding(.leading, 16)
            .padding(.top, 12)
        }
    }

    private var headerPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 9) {
                Image(systemName: "map.fill")
                    .foregroundStyle(GameTheme.lakerGold)
                Text("Custom Map Test")
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(.white)
            }

            Text(viewModel.formattedCoordinateText())
                .font(.caption.monospaced())
                .foregroundStyle(.white.opacity(0.78))

            HStack(spacing: 8) {
                Text(viewModel.formattedMapPositionText())
                Text(viewModel.playerMapPosition.isInsideBounds ? "Inside bounds" : "Outside bounds")
                    .foregroundStyle(viewModel.playerMapPosition.isInsideBounds ? GameTheme.questGreen : GameTheme.questOrange)
            }
            .font(.system(.caption, design: .rounded, weight: .black))
            .foregroundStyle(.white.opacity(0.88))
        }
        .padding(14)
        .background(GameTheme.lakerBlue.opacity(0.92), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(.white.opacity(0.22), lineWidth: 1))
        .shadow(color: .black.opacity(0.2), radius: 14, x: 0, y: 8)
    }
}

#Preview {
    CustomMapTestView()
}
