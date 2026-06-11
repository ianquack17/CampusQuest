import SwiftUI

struct PlayerHUDView: View {
    let progress: PlayerProgressSummary
    let totalPoints: Int
    let harborTokens: Int
    let selectedTeam: Team?
    @State private var scoreBump = false

    var body: some View {
        HStack(spacing: 0) {
            avatar
                .zIndex(1)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    HStack(spacing: 6) {
                        Text("LEVEL \(progress.level)")
                        if let selectedTeam {
                            Image(systemName: selectedTeam.iconName)
                                .font(.system(size: 11, weight: .black))
                                .foregroundStyle(selectedTeam.color)
                        }
                    }
                    .font(.system(size: 12, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.82))

                    Spacer(minLength: 12)

                    HStack(spacing: 10) {
                        HUDValue(icon: "star.fill", value: "\(totalPoints)", color: GameTheme.lakerGold)
                            .scaleEffect(scoreBump ? 1.13 : 1)
                        HUDValue(icon: "anchor.fill", value: "\(harborTokens)", color: .white)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.18))
                            Capsule()
                                .fill(GameTheme.rewardGradient)
                                .frame(width: max(10, proxy.size.width * progress.progressToNextLevel))
                                .shadow(color: GameTheme.lakerGold.opacity(0.45), radius: 5, x: 0, y: 0)
                        }
                    }
                    .frame(height: 10)

                    Text(progress.xpProgressText)
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .padding(.leading, 34)
            .padding(.trailing, 14)
            .padding(.vertical, 11)
            .frame(width: 230)
            .background(
                LinearGradient(
                    colors: [GameTheme.lakerBlue.opacity(0.96), Color(red: 0.0, green: 0.34, blue: 0.72).opacity(0.92)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.24), lineWidth: 1)
            )
            .shadow(color: GameTheme.lakerBlue.opacity(0.34), radius: 18, x: 0, y: 10)
            .offset(x: -28)
        }
        .onChange(of: totalPoints) { _, _ in
            scoreBump = true
            withAnimation(.spring(response: 0.32, dampingFraction: 0.48)) {
                scoreBump = false
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Level \(progress.level), \(progress.xpProgressText), \(totalPoints) total XP, \(harborTokens) Harbor Tokens, team \(selectedTeam?.rawValue ?? "none")")
    }

    private var avatar: some View {
        ZStack {
            Circle()
                .fill(GameTheme.rewardGradient)
                .frame(width: 72, height: 72)
                .shadow(color: GameTheme.lakerGold.opacity(0.36), radius: 16, x: 0, y: 8)

            Circle()
                .stroke(.white, lineWidth: 4)
                .frame(width: 66, height: 66)

            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 44, weight: .bold))
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, GameTheme.lakerBlue)
        }
    }
}


private struct HUDValue: View {
    let icon: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .contentTransition(.numericText())
        }
        .foregroundStyle(.white)
    }
}
