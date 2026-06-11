#if DEBUG
import CoreLocation
import SwiftUI

/// Internal-only controls for testing geofenced quest behavior without walking around campus.
/// The entire file is compiled out of non-debug builds by the surrounding DEBUG flag.
struct DebugMovementPanelView: View {
    @ObservedObject var playerLocationManager: PlayerLocationManager
    let quests: [Quest]
    @Binding var isFogVisible: Bool
    @Binding var isInternalTileGridVisible: Bool
    let onClearRevealPoints: () -> Void
    let onResetAccount: () -> Void

    @State private var isResetConfirmationPresented = false
    @State private var isMinimized = true

    var body: some View {
        Group {
            if isMinimized {
                minimizedButton
            } else {
                expandedPanel
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: isMinimized)
        .confirmationDialog(
            "Reset all local CampusQuest progress?",
            isPresented: $isResetConfirmationPresented,
            titleVisibility: .visible
        ) {
            Button("Reset Account", role: .destructive) {
                onResetAccount()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears quests, discoveries, surveys, Harbor Tokens, cosmetics, team selection, territory influence, exploration, achievements, and fog reveals for this debug build.")
        }
    }

    private var minimizedButton: some View {
        Button {
            isMinimized = false
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "ladybug.fill")
                    .font(.system(size: 16, weight: .black))
                Text("Debug")
                    .font(.caption.bold())
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 13)
            .padding(.vertical, 10)
            .background(GameTheme.lakerBlue.opacity(0.94), in: Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.26), lineWidth: 1))
            .shadow(color: .black.opacity(0.22), radius: 12, x: 0, y: 7)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Expand debug controls")
    }

    private var expandedPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Debug Location")
                    .font(.headline)
                Spacer()
                Button {
                    isMinimized = true
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Minimize debug controls")

                Picker("Mode", selection: $playerLocationManager.mode) {
                    ForEach(PlayerLocationManager.Mode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.menu)
            }

            Text(coordinateText)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)

            movementGrid
                .disabled(playerLocationManager.mode != .debug)
                .opacity(playerLocationManager.mode == .debug ? 1 : 0.45)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(quests) { quest in
                        Button("Teleport: \(quest.title)") {
                            playerLocationManager.teleportToQuest(quest)
                        }
                        .buttonStyle(.bordered)
                        .font(.caption)
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Toggle("Show Fog", isOn: $isFogVisible)
                    .font(.caption.bold())
                Toggle("Show Tile Grid", isOn: $isInternalTileGridVisible)
                    .font(.caption.bold())

                Button {
                    onClearRevealPoints()
                } label: {
                    Label("Clear Fog Reveals", systemImage: "eraser.fill")
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            Divider()

            Button(role: .destructive) {
                isResetConfirmationPresented = true
            } label: {
                Label("Reset Test Account", systemImage: "arrow.counterclockwise.circle.fill")
                    .font(.caption.bold())
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 16, x: 0, y: 8)
    }

    private var movementGrid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            GridRow {
                Color.clear.frame(width: 74, height: 1)
                movementButton("North", direction: .north)
                Color.clear.frame(width: 74, height: 1)
            }
            GridRow {
                movementButton("West", direction: .west)
                movementButton("South", direction: .south)
                movementButton("East", direction: .east)
            }
        }
    }

    private func movementButton(_ title: String, direction: DebugMovementDirection) -> some View {
        Button(title) {
            playerLocationManager.moveDebugPlayer(direction: direction)
        }
        .buttonStyle(.borderedProminent)
        .font(.caption.bold())
        .frame(width: 74)
    }

    private var coordinateText: String {
        guard let coordinate = playerLocationManager.currentLocation?.coordinate else {
            return "lat: unavailable, lon: unavailable"
        }

        return String(format: "lat: %.6f, lon: %.6f", coordinate.latitude, coordinate.longitude)
    }
}
#endif
