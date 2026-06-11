import SwiftUI

struct QuestCompletionRewardView: View {
    let reward: QuestRewardEvent
    let dismissAction: () -> Void

    @State private var appeared = false
    @State private var sparkleRotation = 0.0

    var body: some View {
        ZStack {
            GameTheme.heroGradient
                .ignoresSafeArea()

            Circle()
                .fill(GameTheme.lakerGold.opacity(0.22))
                .frame(width: 360, height: 360)
                .blur(radius: 18)
                .offset(y: -120)

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    ForEach(0..<10, id: \.self) { index in
                        Image(systemName: "sparkle")
                            .font(.title2.bold())
                            .foregroundStyle(GameTheme.lakerGold)
                            .offset(y: -118)
                            .rotationEffect(.degrees(Double(index) * 36 + sparkleRotation))
                    }

                    QuestIconView(status: .completed, size: 132)
                        .scaleEffect(appeared ? 1 : 0.45)
                        .rotationEffect(.degrees(appeared ? 0 : -12))
                }

                VStack(spacing: 10) {
                    Text("QUEST COMPLETE")
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    Text(reward.questTitle)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.86))
                        .multilineTextAlignment(.center)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 18)

                VStack(spacing: 12) {
                    RewardRow(title: "Points Earned", value: "+\(reward.pointsEarned)")
                    RewardRow(title: "Total Score", value: "\(reward.updatedTotalScore)")
                }
                .padding(18)
                .background(.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .padding(.horizontal, 28)
                .scaleEffect(appeared ? 1 : 0.9)

                Button(action: dismissAction) {
                    Text("Back to Map")
                        .font(.system(.headline, design: .rounded, weight: .black))
                        .foregroundStyle(GameTheme.lakerBlue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(.white, in: Capsule())
                        .shadow(color: .black.opacity(0.18), radius: 14, x: 0, y: 8)
                }
                .padding(.horizontal, 34)
                .padding(.top, 8)

                Spacer()
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.62)) {
                appeared = true
            }
            withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                sparkleRotation = 360
            }
        }
    }
}

private struct RewardRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(.subheadline, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)
                .contentTransition(.numericText())
        }
    }
}
