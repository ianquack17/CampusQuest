import SwiftUI

struct QuestIconView: View {
    let status: QuestStatus
    var size: CGFloat = 82

    var body: some View {
        ZStack {
            Circle()
                .fill(background)
                .frame(width: size, height: size)
                .shadow(color: color.opacity(0.35), radius: 18, x: 0, y: 10)

            Circle()
                .stroke(.white.opacity(0.88), lineWidth: size * 0.07)
                .frame(width: size * 0.86, height: size * 0.86)

            Image(systemName: symbolName)
                .font(.system(size: size * 0.38, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 2)
        }
        .accessibilityLabel(status.title)
    }

    private var symbolName: String {
        switch status {
        case .undiscovered: return "questionmark"
        case .discovered: return "sparkle.magnifyingglass"
        case .available: return "bolt.fill"
        case .completed: return "checkmark"
        }
    }

    private var color: Color {
        switch status {
        case .undiscovered: return .gray
        case .discovered: return GameTheme.questBlue
        case .available: return GameTheme.questOrange
        case .completed: return GameTheme.questGreen
        }
    }

    private var background: LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.95), color.opacity(0.72)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
