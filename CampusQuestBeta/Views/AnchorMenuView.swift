import SwiftUI

enum AnchorMenuAction: String, CaseIterable, Identifiable {
    case quests = "Quests"
    case discoveries = "Discoveries"
    case exploration = "Explore"
    case profile = "Profile"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .quests: return "map.fill"
        case .discoveries: return "sparkle.magnifyingglass"
        case .exploration: return "map.circle.fill"
        case .profile: return "person.fill"
        }
    }
}

struct AnchorMenuView: View {
    @Binding var isOpen: Bool
    let actionHandler: (AnchorMenuAction) -> Void

    var body: some View {
        ZStack {
            if isOpen {
                actionRow
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.72).combined(with: .opacity),
                            removal: .scale(scale: 0.82).combined(with: .opacity)
                        )
                    )
            } else {
                anchorButton
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.72).combined(with: .opacity),
                            removal: .scale(scale: 0.55).combined(with: .opacity)
                        )
                    )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .frame(height: 92)
        .animation(.spring(response: 0.42, dampingFraction: 0.72), value: isOpen)
    }

    private var anchorButton: some View {
        Button {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.7)) {
                isOpen = true
            }
        } label: {
            ZStack {
                Circle()
                    .fill(GameTheme.heroGradient)
                    .frame(width: 78, height: 78)
                    .shadow(color: GameTheme.lakerBlue.opacity(0.42), radius: 22, x: 0, y: 12)

                Circle()
                    .stroke(GameTheme.lakerGold, lineWidth: 4)
                    .frame(width: 68, height: 68)

                Image(systemName: "anchor.fill")
                    .font(.system(size: 31, weight: .black))
                    .foregroundStyle(.white)
            }
        }
        .accessibilityLabel("Open navigation menu")
    }

    private var actionRow: some View {
        HStack(spacing: 8) {
            ForEach(AnchorMenuAction.allCases) { action in
                actionButton(action)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .stroke(.white.opacity(0.34), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.22), radius: 20, x: 0, y: 10)
        .accessibilityLabel("Navigation actions")
    }

    private func actionButton(_ action: AnchorMenuAction) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                isOpen = false
            }
            actionHandler(action)
        } label: {
            VStack(spacing: 5) {
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 54, height: 54)
                    Image(systemName: action.iconName)
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(GameTheme.lakerBlue)
                }

                Text(action.rawValue)
                    .font(.system(size: 10, weight: .black, design: .rounded))
                    .foregroundStyle(GameTheme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .padding(.vertical, 2)
            .frame(minWidth: 74)
        }
    }
}
