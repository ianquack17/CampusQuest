import SwiftUI

struct DiscoveryCardView: View {
    let discovery: Discovery
    let isUnlocked: Bool
    let distanceText: String

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? rarityColor : .gray.opacity(0.55))
                    .frame(width: 62, height: 62)
                    .shadow(color: rarityColor.opacity(isUnlocked ? 0.2 : 0), radius: 12, x: 0, y: 7)
                Image(systemName: isUnlocked ? discovery.iconName : "lock.fill")
                    .font(.system(size: 25, weight: .black))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(discovery.category.rawValue.uppercased())
                        .font(.system(size: 9, weight: .black, design: .rounded))
                        .foregroundStyle(rarityColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(rarityColor.opacity(0.12), in: Capsule())

                    Spacer()

                    Text(isUnlocked ? discovery.rarity.rawValue : "Locked")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(isUnlocked ? rarityColor : .gray, in: Capsule())
                }

                Text(isUnlocked ? discovery.title : "Unknown Discovery")
                    .font(.system(.headline, design: .rounded, weight: .black))
                    .foregroundStyle(GameTheme.ink)

                Text(isUnlocked ? discovery.description : "Explore campus to reveal this collectible.")
                    .font(.system(.caption, design: .rounded, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label("\(discovery.xpReward) XP", systemImage: "sparkles")
                    Label(distanceText, systemImage: "location.fill")
                }
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(
            LinearGradient(colors: [.white, rarityColor.opacity(isUnlocked ? 0.08 : 0.03)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 26, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(rarityColor.opacity(isUnlocked ? 0.2 : 0.08), lineWidth: 1))
        .shadow(color: rarityColor.opacity(isUnlocked ? 0.12 : 0.04), radius: 13, x: 0, y: 8)
    }

    private var rarityColor: Color {
        switch discovery.rarity {
        case .common: return GameTheme.questGreen
        case .rare: return GameTheme.questBlue
        case .epic: return Color(red: 0.56, green: 0.25, blue: 0.95)
        case .legendary: return GameTheme.lakerGold
        }
    }
}
