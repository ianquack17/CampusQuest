import SwiftUI

struct DiscoveryUnlockView: View {
    let event: DiscoveryUnlockEvent
    let dismissAction: () -> Void
    @State private var appeared = false
    @State private var ringRotation = 0.0

    var body: some View {
        ZStack {
            LinearGradient(colors: [rarityColor, GameTheme.lakerBlue], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            Circle()
                .fill(.white.opacity(0.16))
                .frame(width: 360, height: 360)
                .blur(radius: 22)
                .offset(y: -120)

            VStack(spacing: 22) {
                Spacer()

                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.3), lineWidth: 10)
                        .frame(width: 154, height: 154)
                        .rotationEffect(.degrees(ringRotation))
                    Circle()
                        .fill(.white)
                        .frame(width: 124, height: 124)
                        .shadow(color: .black.opacity(0.18), radius: 22, x: 0, y: 12)
                    Image(systemName: event.discovery.iconName)
                        .font(.system(size: 54, weight: .black))
                        .foregroundStyle(rarityColor)
                }
                .scaleEffect(appeared ? 1 : 0.55)

                VStack(spacing: 9) {
                    Text("DISCOVERY UNLOCKED")
                        .font(.system(.largeTitle, design: .rounded, weight: .black))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    Text(event.discovery.title)
                        .font(.system(.title3, design: .rounded, weight: .black))
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                    Text(event.discovery.description)
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .foregroundStyle(.white.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 26)
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 18)

                VStack(spacing: 12) {
                    RewardLine(title: "Category", value: event.discovery.category.rawValue)
                    RewardLine(title: "Rarity", value: event.discovery.rarity.rawValue)
                    RewardLine(title: "XP Earned", value: "+\(event.discovery.xpReward)")
                    RewardLine(title: "Total XP", value: "\(event.updatedTotalXP)")
                }
                .padding(18)
                .background(.white.opacity(0.96), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                .padding(.horizontal, 28)

                Button(action: dismissAction) {
                    Text("Keep Exploring")
                        .font(.system(.headline, design: .rounded, weight: .black))
                        .foregroundStyle(rarityColor)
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
            withAnimation(.spring(response: 0.65, dampingFraction: 0.62)) { appeared = true }
            withAnimation(.linear(duration: 7).repeatForever(autoreverses: false)) { ringRotation = 360 }
        }
    }

    private var rarityColor: Color {
        switch event.discovery.rarity {
        case .common: return GameTheme.questGreen
        case .rare: return GameTheme.questBlue
        case .epic: return Color(red: 0.56, green: 0.25, blue: 0.95)
        case .legendary: return GameTheme.lakerGold
        }
    }
}

private struct RewardLine: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).font(.system(.subheadline, design: .rounded, weight: .bold)).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.system(.title3, design: .rounded, weight: .black)).foregroundStyle(GameTheme.ink)
        }
    }
}
