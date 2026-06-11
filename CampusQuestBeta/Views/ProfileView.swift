import SwiftUI

struct ProfileView: View {
    @ObservedObject var viewModel: QuestMapViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.90, green: 0.96, blue: 1.0), .white], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        profileHero
                        explorationCard
                        achievementsCard
                    }
                    .padding(18)
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(.body, design: .rounded, weight: .black))
                }
            }
        }
    }

    private var profileHero: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(GameTheme.rewardGradient).frame(width: 96, height: 96)
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 62, weight: .black))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, GameTheme.lakerBlue)
            }

            VStack(spacing: 5) {
                Text("Campus Explorer")
                    .font(.system(.title2, design: .rounded, weight: .black))
                Text(viewModel.selectedTeam?.rawValue ?? "No team selected")
                    .font(.system(.subheadline, design: .rounded, weight: .bold))
                    .foregroundStyle(.white.opacity(0.78))
            }

            HStack(spacing: 10) {
                ProfileMetric(title: "Level", value: "\(viewModel.playerProgress.level)")
                ProfileMetric(title: "XP", value: "\(viewModel.totalPoints)")
                ProfileMetric(title: "Tokens", value: "\(viewModel.harborTokens)")
            }
        }
        .foregroundStyle(.white)
        .padding(22)
        .background(GameTheme.heroGradient, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: GameTheme.lakerBlue.opacity(0.3), radius: 22, x: 0, y: 12)
    }

    private var explorationCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            Text("Exploration")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)
            Text("\(viewModel.explorationProgressSummary.discoveredTiles) of \(viewModel.explorationProgressSummary.totalTiles) tiles discovered")
                .font(.system(.callout, design: .rounded, weight: .bold))
                .foregroundStyle(.secondary)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(GameTheme.lakerBlue.opacity(0.12))
                    Capsule()
                        .fill(GameTheme.questGreen)
                        .frame(width: max(10, proxy.size.width * viewModel.explorationProgressSummary.completionPercentage))
                }
            }
            .frame(height: 12)
            Text(viewModel.explorationProgressSummary.percentageText)
                .font(.system(.headline, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.questGreen)
        }
        .padding(18)
        .background(.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var achievementsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Badges")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(GameTheme.ink)
            ForEach(viewModel.achievements) { achievement in
                HStack {
                    Image(systemName: achievement.iconName)
                        .foregroundStyle(viewModel.isAchievementUnlocked(achievement) ? GameTheme.lakerGold : .gray)
                    Text(achievement.title)
                        .font(.system(.subheadline, design: .rounded, weight: .black))
                    Spacer()
                    Text(viewModel.isAchievementUnlocked(achievement) ? "Unlocked" : "Locked")
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .padding(18)
        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

private struct ProfileMetric: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(.headline, design: .rounded, weight: .black))
            Text(title.uppercased())
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .background(.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}
